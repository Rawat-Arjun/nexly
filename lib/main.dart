import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nexly/firebase_options.dart';

import 'app/app.dart';
import 'config/api_config.dart';
import 'features/auth/data/services/api_user_profile_repository.dart';
import 'features/auth/data/services/backend_api_client.dart';
import 'features/auth/data/services/firebase_auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final authService = FirebaseAuthService(FirebaseAuth.instance);
  final profileRepository = ApiUserProfileRepository(
    BackendApiClient(baseUrl: ApiConfig.baseUrl, authService: authService),
  );
  runApp(
    NexlyApp(authService: authService, profileRepository: profileRepository),
  );
}
