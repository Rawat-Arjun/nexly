import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/widgets/app_bottom_navigation.dart';
import '../../domain/repositories/clinic_management_repository.dart';
import '../clinic_workspace_controller.dart';
import 'clinic_dashboard_screen.dart';
import 'clinic_doctors_screen.dart';
import 'clinic_profile_screen.dart';
import 'clinic_queue_screen.dart';

class ClinicNavigationShell extends StatefulWidget {
  const ClinicNavigationShell({required this.repository, super.key});

  final ClinicManagementRepository repository;

  @override
  State<ClinicNavigationShell> createState() => _ClinicNavigationShellState();
}

class _ClinicNavigationShellState extends State<ClinicNavigationShell> {
  static const _destinations = <AppNavigationDestination>[
    AppNavigationDestination(
      icon: Icons.dashboard_outlined,
      label: 'Dashboard',
    ),
    AppNavigationDestination(
      icon: Icons.confirmation_number_outlined,
      label: 'Queue',
    ),
    AppNavigationDestination(
      icon: Icons.medical_services_outlined,
      label: 'Doctors',
    ),
    AppNavigationDestination(
      icon: Icons.person_outline_rounded,
      label: 'Profile',
    ),
  ];

  late final ClinicWorkspaceController _workspace;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _workspace = ClinicWorkspaceController(widget.repository);
    unawaited(_workspace.refreshClinics());
  }

  @override
  void dispose() {
    _workspace.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _workspace,
      builder: (context, _) {
        final clinic = _workspace.selectedClinic;
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              ClinicDashboardScreen(
                workspace: _workspace,
                clinic: clinic,
                onOpenQueue: () => _selectDestination(1),
                onOpenDoctors: () => _selectDestination(2),
                onOpenProfile: () => _selectDestination(3),
              ),
              ClinicQueueScreen(
                workspace: _workspace,
                clinic: clinic,
                isVisible: _selectedIndex == 1,
              ),
              ClinicDoctorsScreen(
                workspace: _workspace,
                clinic: clinic,
                onOpenDashboard: () => _selectDestination(0),
              ),
              ClinicProfileScreen(
                workspace: _workspace,
                clinic: clinic,
                onOpenDashboard: () => _selectDestination(0),
              ),
            ],
          ),
          bottomNavigationBar: AppBottomNavigation(
            destinations: _destinations,
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectDestination,
          ),
        );
      },
    );
  }

  void _selectDestination(int index) {
    setState(() => _selectedIndex = index);
  }
}
