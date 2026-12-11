import 'package:flutter/material.dart';
import 'package:meribaari/features/auth/presentation/screens/auth_welcome_screen.dart';
import 'theme/app_theme.dart';

class NexlyApp extends StatelessWidget {
  const NexlyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nexly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AuthWelcomeScreen(),
    );
  }
}
