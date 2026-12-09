import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode;

import '../../data/datasources/mock_queue_data_source.dart';
import '../../data/datasources/mock_clinic_data.dart';
import '../../domain/entities/clinic.dart';
import '../../../clinic/presentation/screens/clinic_staff_dashboard_screen.dart';
import 'clinic_details_screen.dart';
import '../widgets/clinic_list_section.dart';
import '../widgets/clinic_search_field.dart';
import '../widgets/home_header.dart';
import '../widgets/patient_bottom_navigation.dart';
import '../widgets/welcome_section.dart';

class PatientHomeScreen extends StatefulWidget {
  const PatientHomeScreen({super.key, this.clinics = mockClinicData});

  final List<Clinic> clinics;

  @override
  State<PatientHomeScreen> createState() => _PatientHomeScreenState();
}

class _PatientHomeScreenState extends State<PatientHomeScreen> {
  static const _categories = [
    'All',
    'General Physician',
    'Dentist',
    'Dermatologist',
  ];

  final _queueDataSource = MockQueueDataSource();
  final _searchController = TextEditingController();
  String _selectedCategory = 'All';

  List<Clinic> get _filteredClinics {
    final query = _searchController.text.trim().toLowerCase();
    return widget.clinics.where((clinic) {
      final matchesCategory =
          _selectedCategory == 'All' || clinic.specialty == _selectedCategory;
      final matchesQuery =
          query.isEmpty ||
          clinic.name.toLowerCase().contains(query) ||
          clinic.doctor.toLowerCase().contains(query) ||
          clinic.address.toLowerCase().contains(query) ||
          clinic.specialty.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _openClinicDetails(Clinic clinic) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClinicDetailsScreen(
          clinic: clinic,
          queueDataSource: _queueDataSource,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _queueDataSource.dispose();
    _searchController.dispose();
    super.dispose();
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
                      ClinicListSection(
                        clinics: clinics,
                        categories: _categories,
                        selectedCategory: _selectedCategory,
                        queueDataSource: _queueDataSource,
                        onCategorySelected: (category) {
                          setState(() => _selectedCategory = category);
                        },
                        onClinicSelected: _openClinicDetails,
                      ),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const PatientBottomNavigation(),
      floatingActionButton: kDebugMode
          ? FloatingActionButton.extended(
              heroTag: 'dev-clinic-staff-dashboard',
              tooltip: 'Development only: open staff dashboard',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ClinicStaffDashboardScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.medical_information_outlined),
              label: const Text('DEV · Staff Dashboard'),
            )
          : null,
    );
  }
}
