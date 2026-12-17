import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nexly/firebase_options.dart';

import 'app/app.dart';
import 'config/api_config.dart';
import 'features/auth/data/services/api_user_profile_repository.dart';
import 'features/auth/data/services/backend_api_client.dart';
import 'features/auth/data/services/firebase_auth_service.dart';
import 'features/clinic/data/repositories/api_clinic_management_repository.dart';
import 'features/patient/data/repositories/api_patient_clinic_repository.dart';
import 'features/patient/data/repositories/api_patient_queue_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final authService = FirebaseAuthService(FirebaseAuth.instance);
  final apiClient = BackendApiClient(
    baseUrl: ApiConfig.baseUrl,
    authService: authService,
  );
  final profileRepository = ApiUserProfileRepository(
    apiClient,
  );
  runApp(
    NexlyApp(
      authService: authService,
      profileRepository: profileRepository,
      patientClinicRepository: ApiPatientClinicRepository(apiClient),
      patientQueueRepository: ApiPatientQueueRepository(apiClient),
      clinicManagementRepository: ApiClinicManagementRepository(apiClient),
    ),
  );
}
