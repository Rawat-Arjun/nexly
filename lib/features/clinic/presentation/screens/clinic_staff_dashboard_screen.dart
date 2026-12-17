import 'package:flutter/material.dart';

import '../../../auth/presentation/widgets/auth_account_menu.dart';

class ClinicStaffDashboardScreen extends StatelessWidget {
  const ClinicStaffDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text('Clinic Staff Dashboard'),
        actions: const [AuthAccountMenu(), SizedBox(width: 12)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.medical_services_outlined,
                  color: Color(0xFF117B6C),
                  size: 44,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Clinic queue management is unavailable',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF183B35),
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'The backend does not currently provide the clinics owned '
                  'by this account. Queue management needs the clinic and '
                  'doctor IDs, so sample queue data is not shown.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.blueGrey.shade600,
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
