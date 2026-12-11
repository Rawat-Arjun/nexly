import 'package:flutter/material.dart';

import '../models/auth_account_role.dart';
import '../widgets/auth_components.dart';
import 'auth_method_choice_screen.dart';
import 'auth_registration_screen.dart';

class RegistrationRoleSelectionScreen extends StatefulWidget {
  const RegistrationRoleSelectionScreen({super.key});

  @override
  State<RegistrationRoleSelectionScreen> createState() =>
      _RegistrationRoleSelectionScreenState();
}

class _RegistrationRoleSelectionScreenState
    extends State<RegistrationRoleSelectionScreen> {
  AuthAccountRole? _selectedRole;

  void _continue() {
    final role = _selectedRole;
    if (role == null) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthMethodChoiceScreen(
          title: role == AuthAccountRole.clinic
              ? 'Set up your clinic account'
              : 'Create your patient account',
          onEmailSelected: () => _openRegistration(role, AuthMethod.email),
          onPhoneSelected: () => _openRegistration(role, AuthMethod.phone),
        ),
      ),
    );
  }

  void _openRegistration(AuthAccountRole role, AuthMethod method) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthRegistrationScreen(role: role, method: method),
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
            title: 'How would you like to use Nexly?',
            subtitle: 'Choose the account type that best describes you.',
          ),
          const SizedBox(height: 24),
          AuthRoleCard(
            role: AuthAccountRole.patient,
            description: 'Find clinics, join queues and track your turn.',
            icon: Icons.person_outline_rounded,
            selected: _selectedRole == AuthAccountRole.patient,
            onTap: () =>
                setState(() => _selectedRole = AuthAccountRole.patient),
          ),
          const SizedBox(height: 12),
          AuthRoleCard(
            role: AuthAccountRole.clinic,
            description: 'Manage your clinic and organize patient queues.',
            icon: Icons.local_hospital_outlined,
            selected: _selectedRole == AuthAccountRole.clinic,
            onTap: () => setState(() => _selectedRole = AuthAccountRole.clinic),
          ),
          const SizedBox(height: 22),
          AuthPrimaryButton(
            label: 'Continue',
            onPressed: _selectedRole == null ? null : _continue,
            icon: Icons.arrow_forward_rounded,
          ),
        ],
      ),
    );
  }
}
