import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/widgets/app_bottom_navigation.dart';
import '../../../auth/domain/errors/api_failure.dart';
import '../../../auth/domain/errors/auth_failure.dart';
import '../../domain/entities/patient_clinic.dart';
import '../../domain/repositories/patient_clinic_repository.dart';
import '../widgets/clinic_category_filter.dart';
import '../widgets/clinic_search_field.dart';
import '../widgets/home_header.dart';
import '../widgets/patient_clinic_card.dart';
import '../widgets/patient_navigation_destinations.dart';
import '../widgets/welcome_section.dart';
import 'clinic_details_screen.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({
    required this.repository,
    super.key,
    this.showBottomNavigation = true,
    this.onNavigationSelected,
    this.onQueueJoined,
  });

  final PatientClinicRepository repository;
  final bool showBottomNavigation;
  final ValueChanged<int>? onNavigationSelected;
  final VoidCallback? onQueueJoined;

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  final _searchController = TextEditingController();
  List<PatientClinic> _clinics = const [];
  String _selectedSpecialty = 'All';
  String? _errorMessage;
  bool _isLoading = true;

  List<String> get _specialties {
    final specialties =
        _clinics
            .expand((clinic) => clinic.doctors)
            .map((doctor) => doctor.specialization)
            .toSet()
            .toList()
          ..sort();
    return ['All', ...specialties];
  }

  List<PatientClinic> get _filteredClinics {
    final query = _searchController.text.trim().toLowerCase();
    return _clinics.where((clinic) {
      final matchesSpecialty =
          _selectedSpecialty == 'All' ||
          clinic.doctors.any(
            (doctor) => doctor.specialization == _selectedSpecialty,
          );
      final matchesQuery =
          query.isEmpty ||
          clinic.name.toLowerCase().contains(query) ||
          clinic.city.toLowerCase().contains(query) ||
          clinic.doctors.any(
            (doctor) =>
                doctor.name.toLowerCase().contains(query) ||
                doctor.specialization.toLowerCase().contains(query),
          );
      return matchesSpecialty && matchesQuery;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_loadClinics());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClinics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final clinics = await widget.repository.getClinics();
      if (!mounted) {
        return;
      }
      setState(() {
        _clinics = clinics;
        if (!_specialties.contains(_selectedSpecialty)) {
          _selectedSpecialty = 'All';
        }
        _isLoading = false;
      });
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _errorMessage = failure.message;
          _isLoading = false;
        });
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() {
          _errorMessage = failure.message;
          _isLoading = false;
        });
      }
    }
  }

  void _openClinic(PatientClinic clinic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClinicDetailsScreen(
          clinic: clinic,
          repository: widget.repository,
          onQueueJoined: widget.onQueueJoined,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final clinics = _filteredClinics;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const HomeHeader(),
                      const SizedBox(height: 32),
                      const WelcomeSection(),
                      const SizedBox(height: 24),
                      ClinicSearchField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        onClear: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      ),
                      const SizedBox(height: 30),
                      _buildClinicSection(clinics),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: widget.showBottomNavigation
          ? AppBottomNavigation(
              destinations: patientNavigationDestinations,
              selectedIndex: 0,
              onDestinationSelected: widget.onNavigationSelected ?? (_) {},
            )
          : null,
    );
  }

  Widget _buildClinicSection(List<PatientClinic> clinics) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clinics',
                    style: TextStyle(
                      color: Color(0xFF183B35),
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Explore clinics and their doctors',
                    style: TextStyle(color: Color(0xFF7C8D89), fontSize: 12),
                  ),
                ],
              ),
            ),
            if (!_isLoading && _errorMessage == null)
              Text(
                '${clinics.length} ${clinics.length == 1 ? 'clinic' : 'clinics'}',
                style: const TextStyle(
                  color: Color(0xFF648079),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 38),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF117B6C)),
            ),
          )
        else if (_errorMessage case final message?)
          _ClinicLoadError(message: message, onRetry: _loadClinics)
        else ...[
          ClinicCategoryFilter(
            categories: _specialties,
            selectedCategory: _selectedSpecialty,
            onSelected: (specialty) {
              setState(() => _selectedSpecialty = specialty);
            },
          ),
          const SizedBox(height: 16),
          if (_clinics.isEmpty)
            const _ClinicEmptyState(
              title: 'No clinics available',
              message: 'There are no active clinics to show right now.',
            )
          else if (clinics.isEmpty)
            const _ClinicEmptyState(
              title: 'No clinics found',
              message: 'Try a different search or specialty.',
            )
          else
            ...clinics.map(
              (clinic) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: PatientClinicCard(
                  clinic: clinic,
                  onTap: () => _openClinic(clinic),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ClinicEmptyState extends StatelessWidget {
  const _ClinicEmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7EEEB)),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: Color(0xFF76A49A),
            size: 34,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF183B35),
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF7C8D89), fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _ClinicLoadError extends StatelessWidget {
  const _ClinicLoadError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message, style: const TextStyle(color: Color(0xFF8E3F3A))),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}
