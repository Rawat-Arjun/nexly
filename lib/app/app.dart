import 'package:flutter/material.dart';
import 'package:meribaari/features/patient/presentation/screens/patient_home_screen.dart';
import 'theme/app_theme.dart';

class MeriBaariApp extends StatelessWidget {
  const MeriBaariApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MeriBaari',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const PatientHomeScreen(),
    );
  }
}
