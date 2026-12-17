import 'package:flutter/material.dart';

import '../features/auth/domain/services/auth_service.dart';
import '../features/auth/domain/services/user_profile_repository.dart';
import '../features/auth/presentation/auth_session_controller.dart';
import '../features/auth/presentation/auth_session_scope.dart';
import '../features/auth/presentation/auth_service_scope.dart';
import '../features/auth/presentation/screens/auth_state_gate.dart';
import '../features/clinic/domain/repositories/clinic_management_repository.dart';
import '../features/patient/domain/repositories/patient_clinic_repository.dart';
import '../features/patient/domain/repositories/patient_queue_repository.dart';
import 'theme/app_theme.dart';

class NexlyApp extends StatefulWidget {
  const NexlyApp({
    required this.authService,
    required this.profileRepository,
    required this.patientClinicRepository,
    required this.patientQueueRepository,
    required this.clinicManagementRepository,
    super.key,
  });

  final AuthService authService;
  final UserProfileRepository profileRepository;
  final PatientClinicRepository patientClinicRepository;
  final PatientQueueRepository patientQueueRepository;
  final ClinicManagementRepository clinicManagementRepository;

  @override
  State<NexlyApp> createState() => _NexlyAppState();
}

class _NexlyAppState extends State<NexlyApp> {
  late final AuthSessionController _sessionController;

  @override
  void initState() {
    super.initState();
    _sessionController = AuthSessionController(
      authService: widget.authService,
      profileRepository: widget.profileRepository,
    );
  }

  @override
  void dispose() {
    _sessionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthServiceScope(
      authService: widget.authService,
      child: AuthSessionScope(
        controller: _sessionController,
        child: MaterialApp(
          title: 'Nexly',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: AuthStateGate(
            controller: _sessionController,
            clinicRepository: widget.patientClinicRepository,
            queueRepository: widget.patientQueueRepository,
            clinicManagementRepository: widget.clinicManagementRepository,
          ),
        ),
      ),
    );
  }
}
