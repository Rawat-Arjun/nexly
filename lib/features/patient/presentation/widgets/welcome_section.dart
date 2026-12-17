import 'package:flutter/material.dart';

import '../../../auth/presentation/auth_session_scope.dart';
import '../../../auth/presentation/models/auth_session_state.dart';

class WelcomeSection extends StatelessWidget {
  const WelcomeSection({super.key});

  @override
  Widget build(BuildContext context) {
    final sessionState = AuthSessionScope.of(context).state;
    final greeting = switch (sessionState) {
      AuthSessionProfileReady(:final profile) => 'Welcome back, ${profile.name}',
      _ => 'Welcome to Nexly',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          greeting,
          style: TextStyle(
            color: Color(0xFF52706A),
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Skip the wait.\n'),
              TextSpan(
                text: 'Know your turn.',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
          style: const TextStyle(
            color: Color(0xFF173B35),
            fontSize: 32,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Find trusted care nearby and make your visit a little easier.',
          style: TextStyle(color: Color(0xFF6D7F7B), fontSize: 14, height: 1.5),
        ),
      ],
    );
  }
}
