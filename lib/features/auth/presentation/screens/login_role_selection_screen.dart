import 'package:flutter/material.dart';

import '../models/auth_account_role.dart';
import '../widgets/auth_components.dart';
import 'auth_method_choice_screen.dart';
import 'auth_login_screen.dart';

class LoginRoleSelectionScreen extends StatelessWidget {
  const LoginRoleSelectionScreen({super.key});

  void _openLogin(BuildContext context, AuthAccountRole role) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthMethodChoiceScreen(
          title: role.loginLabel,
          onEmailSelected: () =>
              _openLoginForm(context, role, AuthMethod.email),
          onPhoneSelected: () =>
              _openLoginForm(context, role, AuthMethod.phone),
        ),
      ),
    );
  }

  void _openLoginForm(
    BuildContext context,
    AuthAccountRole role,
    AuthMethod method,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthLoginScreen(role: role, method: method),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthPageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthHeading(
            title: 'Welcome back',
            subtitle: 'Select the account you would like to sign in to.',
          ),
          const SizedBox(height: 24),
          _LoginOption(
            title: 'Patient Login',
            description: 'Access your clinic search and queue updates.',
            icon: Icons.person_outline_rounded,
            onTap: () => _openLogin(context, AuthAccountRole.patient),
          ),
          const SizedBox(height: 12),
          _LoginOption(
            title: 'Clinic Login',
            description: 'Manage your clinic and patient queue.',
            icon: Icons.local_hospital_outlined,
            onTap: () => _openLogin(context, AuthAccountRole.clinic),
          ),
        ],
      ),
    );
  }
}

class _LoginOption extends StatelessWidget {
  const _LoginOption({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AuthPalette.border),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AuthPalette.paleTeal,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: AuthPalette.primary, size: 25),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AuthPalette.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: AuthPalette.muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AuthPalette.primary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
