import 'package:flutter/material.dart';

import '../../../auth/presentation/widgets/auth_account_menu.dart';

class PatientQueueHistoryScreen extends StatelessWidget {
  const PatientQueueHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text('Queue History'),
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
                  Icons.history_rounded,
                  color: Color(0xFF117B6C),
                  size: 42,
                ),
                const SizedBox(height: 14),
                const Text(
                  'Queue history is not available yet',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF183B35),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'The backend does not currently provide a patient queue '
                  'history endpoint. No sample or placeholder records are '
                  'shown here.',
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
