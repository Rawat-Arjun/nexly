import 'package:flutter/material.dart';

import '../widgets/auth_components.dart';
import 'login_role_selection_screen.dart';
import 'registration_role_selection_screen.dart';

class AuthWelcomeScreen extends StatelessWidget {
  const AuthWelcomeScreen({super.key});

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginRoleSelectionScreen()),
    );
  }

  void _openRegistration(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const RegistrationRoleSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageFrame(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: AuthPalette.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0B183B35),
                  blurRadius: 26,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AuthPalette.paleTeal,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'CARE, WITHOUT THE WAIT',
                    style: TextStyle(
                      color: AuthPalette.primaryDark,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 23),
                const Text(
                  'Welcome to Nexly',
                  style: TextStyle(
                    color: AuthPalette.ink,
                    fontSize: 31,
                    fontWeight: FontWeight.w800,
                    height: 1.12,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Better Queues. Better Experiences.',
                  style: TextStyle(
                    color: AuthPalette.muted,
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 27),
                const _QueueIllustration(),
              ],
            ),
          ),
          const SizedBox(height: 26),
          AuthPrimaryButton(
            label: 'Login',
            onPressed: () => _openLogin(context),
            icon: Icons.login_rounded,
          ),
          const SizedBox(height: 12),
          AuthOutlinedButton(
            label: 'Create Account',
            onPressed: () => _openRegistration(context),
          ),
          const SizedBox(height: 17),
          const Text(
            'A smoother visit starts here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AuthPalette.muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _QueueIllustration extends StatelessWidget {
  const _QueueIllustration();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF5F1), Color(0xFFF3F8F5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AuthPalette.primary,
              borderRadius: BorderRadius.circular(17),
            ),
            child: const Icon(
              Icons.health_and_safety_rounded,
              color: Colors.white,
              size: 29,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your turn, without the wait',
                  style: TextStyle(
                    color: AuthPalette.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Find care and keep your day moving.',
                  style: TextStyle(color: AuthPalette.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_rounded,
            color: AuthPalette.primary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
