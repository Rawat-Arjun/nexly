import 'dart:async';

import 'package:flutter/material.dart';

import '../../../auth/domain/errors/api_failure.dart';
import '../../../auth/domain/errors/auth_failure.dart';
import '../../domain/entities/clinic_owner_clinic.dart';
import '../clinic_workspace_controller.dart';
import '../widgets/clinic_workspace_widgets.dart';

class ClinicDashboardScreen extends StatefulWidget {
  const ClinicDashboardScreen({
    required this.workspace,
    required this.clinic,
    required this.onOpenQueue,
    required this.onOpenDoctors,
    required this.onOpenProfile,
    super.key,
  });

  final ClinicWorkspaceController workspace;
  final ClinicOwnerClinic? clinic;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenDoctors;
  final VoidCallback onOpenProfile;

  @override
  State<ClinicDashboardScreen> createState() => _ClinicDashboardScreenState();
}

class _ClinicDashboardScreenState extends State<ClinicDashboardScreen> {
  List<ClinicDoctor> _doctors = const [];
  List<ClinicQueueBoard> _boards = const [];
  String? _summaryError;
  bool _isSummaryLoading = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_loadSummary(widget.clinic));
  }

  @override
  void didUpdateWidget(ClinicDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clinic?.id != widget.clinic?.id ||
        oldWidget.clinic?.isActive != widget.clinic?.isActive) {
      unawaited(_loadSummary(widget.clinic));
    }
  }

  Future<void> _refresh() async {
    await widget.workspace.refreshClinics();
    await _loadSummary(widget.workspace.selectedClinic);
  }

  Future<void> _loadSummary(ClinicOwnerClinic? clinic) async {
    final generation = ++_loadGeneration;
    if (clinic == null || !clinic.isActive) {
      if (!mounted) return;
      setState(() {
        _doctors = const [];
        _boards = const [];
        _summaryError = null;
        _isSummaryLoading = false;
      });
      return;
    }

    setState(() {
      _isSummaryLoading = true;
      _summaryError = null;
    });
    try {
      final doctors = await widget.workspace.repository.getDoctors(clinic.id);
      final boards = await Future.wait(
        doctors.map(
          (doctor) => widget.workspace.repository.getQueueBoard(
            clinicId: clinic.id,
            doctor: doctor,
          ),
        ),
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _doctors = doctors;
        _boards = boards;
        _isSummaryLoading = false;
      });
    } on ApiFailure catch (failure) {
      if (mounted && generation == _loadGeneration) {
        setState(() {
          _summaryError = failure.message;
          _isSummaryLoading = false;
        });
      }
    } on AuthFailure catch (failure) {
      if (mounted && generation == _loadGeneration) {
        setState(() {
          _summaryError = failure.message;
          _isSummaryLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final clinic = widget.clinic;
    return ClinicWorkspaceScaffold(
      onRefresh: _refresh,
      children: [
        const ClinicPageHeader(
          eyebrow: 'Clinic workspace',
          title: 'Dashboard',
          subtitle:
              'Your clinic’s team, patient flow, and day-to-day operations.',
          icon: Icons.dashboard_outlined,
        ),
        const SizedBox(height: 17),
        if (widget.workspace.isLoading)
          const ClinicLoadingSkeleton()
        else if (widget.workspace.errorMessage case final message?)
          ClinicErrorCard(
            message: message,
            onRetry: widget.workspace.refreshClinics,
          )
        else if (clinic == null)
          _NoClinicSetup(
            onSubmit:
                ({
                  required name,
                  required city,
                  required averageConsultationTime,
                }) async {
                  await widget.workspace.createClinic(
                    name: name,
                    city: city,
                    averageConsultationTime: averageConsultationTime,
                  );
                },
          )
        else ...[
          ClinicSelectionCard(
            clinics: widget.workspace.clinics,
            selectedClinic: clinic,
            onSelected: widget.workspace.selectClinic,
          ),
          const SizedBox(height: 22),
          const ClinicSectionHeading(
            title: 'Today at a glance',
            subtitle: 'Operational information from your clinic',
          ),
          const SizedBox(height: 11),
          if (!clinic.isActive)
            const ClinicUnavailableCard(
              heading: 'This clinic is inactive',
              message:
                  'The clinic record is currently marked inactive. New '
                  'patients cannot join queues until the clinic is reactivated.',
              nextStep:
                  'Clinic reactivation is not supported by the current backend. '
                  'Contact an administrator to restore access.',
              icon: Icons.pause_circle_outline_rounded,
            )
          else if (_isSummaryLoading)
            const ClinicLoadingSkeleton()
          else if (_summaryError case final message?)
            ClinicErrorCard(
              message: message,
              onRetry: () => _loadSummary(clinic),
            )
          else
            _OperationalSummary(doctors: _doctors, boards: _boards),
          const SizedBox(height: 22),
          const ClinicSectionHeading(
            title: 'Quick access',
            subtitle: 'Go directly to a clinic operation',
          ),
          const SizedBox(height: 11),
          _QuickAccessCard(
            onOpenDoctors: widget.onOpenDoctors,
            onOpenQueue: widget.onOpenQueue,
            onOpenProfile: widget.onOpenProfile,
          ),
        ],
      ],
    );
  }
}

class _NoClinicSetup extends StatelessWidget {
  const _NoClinicSetup({required this.onSubmit});

  final Future<void> Function({
    required String name,
    required String city,
    required num averageConsultationTime,
  })
  onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ClinicEmptyStateCard(
          icon: Icons.add_business_outlined,
          title: 'No clinic is registered to this account',
          message:
              'Register your clinic here. It will be linked to the '
              'authenticated owner account on the backend.',
        ),
        const SizedBox(height: 18),
        ClinicDetailsForm(
          key: const ValueKey('new-clinic-form'),
          clinic: null,
          onSubmit: onSubmit,
        ),
      ],
    );
  }
}

class _OperationalSummary extends StatelessWidget {
  const _OperationalSummary({required this.doctors, required this.boards});

  final List<ClinicDoctor> doctors;
  final List<ClinicQueueBoard> boards;

  @override
  Widget build(BuildContext context) {
    final activeDoctors = doctors.where((doctor) => doctor.isActive).length;
    final waitingPatients = boards.fold<int>(
      0,
      (total, board) => total + board.patientsWaiting,
    );
    final servingTokens = boards
        .map((board) => board.currentlyServing?.displayToken)
        .whereType<String>()
        .toList();
    final openSessions = boards
        .where(
          (board) =>
              board.sessionStatus == ClinicQueueSessionStatus.active ||
              board.sessionStatus == ClinicQueueSessionStatus.paused,
        )
        .length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: ClinicColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08163B34),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.medical_services_outlined,
                  label: 'Active doctors',
                  value: '$activeDoctors',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricTile(
                  icon: Icons.groups_2_outlined,
                  label: 'Waiting',
                  value: '$waitingPatients',
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  icon: Icons.play_circle_outline_rounded,
                  label: 'Open sessions',
                  value: '$openSessions',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricTile(
                  icon: Icons.campaign_outlined,
                  label: 'Now serving',
                  value: servingTokens.isEmpty
                      ? 'None'
                      : servingTokens.join(', '),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 75),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: ClinicColors.canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: ClinicColors.primary),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ClinicColors.muted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: ClinicColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessCard extends StatelessWidget {
  const _QuickAccessCard({
    required this.onOpenDoctors,
    required this.onOpenQueue,
    required this.onOpenProfile,
  });

  final VoidCallback onOpenDoctors;
  final VoidCallback onOpenQueue;
  final VoidCallback onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.line),
      ),
      child: Column(
        children: [
          _QuickAccessTile(
            icon: Icons.medical_services_outlined,
            title: 'Manage doctors',
            onTap: onOpenDoctors,
          ),
          const Divider(height: 1, indent: 54, color: ClinicColors.line),
          _QuickAccessTile(
            icon: Icons.confirmation_number_outlined,
            title: 'Open queue',
            onTap: onOpenQueue,
          ),
          const Divider(height: 1, indent: 54, color: ClinicColors.line),
          _QuickAccessTile(
            icon: Icons.settings_outlined,
            title: 'Clinic profile and settings',
            onTap: onOpenProfile,
          ),
        ],
      ),
    );
  }
}

class _QuickAccessTile extends StatelessWidget {
  const _QuickAccessTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, color: ClinicColors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: ClinicColors.ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: ClinicColors.muted,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }
}
