import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/widgets/app_bottom_navigation.dart';
import '../../domain/repositories/patient_clinic_repository.dart';
import '../../domain/repositories/patient_queue_repository.dart';
import '../widgets/patient_navigation_destinations.dart';
import 'patient_home_screen.dart';
import 'patient_my_queue_screen.dart';
import 'patient_profile_screen.dart';
import 'patient_queue_history_screen.dart';

class PatientNavigationShell extends StatefulWidget {
  const PatientNavigationShell({
    required this.clinicRepository,
    required this.queueRepository,
    super.key,
  });

  final PatientClinicRepository clinicRepository;
  final PatientQueueRepository queueRepository;

  @override
  State<PatientNavigationShell> createState() => _PatientNavigationShellState();
}

class _PatientNavigationShellState extends State<PatientNavigationShell> {
  final _queueScreenKey = GlobalKey<PatientMyQueueScreenState>();
  int _selectedIndex = 0;

  void _selectDestination(int index) {
    setState(() => _selectedIndex = index);
    if (index == 1) {
      unawaited(_queueScreenKey.currentState?.refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      PatientHomeScreen(
        repository: widget.clinicRepository,
        showBottomNavigation: false,
        onNavigationSelected: _selectDestination,
        onQueueJoined: () => _selectDestination(1),
      ),
      PatientMyQueueScreen(
        key: _queueScreenKey,
        repository: widget.queueRepository,
        isVisible: _selectedIndex == 1,
      ),
      const PatientQueueHistoryScreen(),
      const PatientProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: screens),
      bottomNavigationBar: AppBottomNavigation(
        destinations: patientNavigationDestinations,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectDestination,
      ),
    );
  }
}
