import 'package:flutter/material.dart';

import '../models/auth_account_role.dart';
import '../widgets/auth_components.dart';
import 'auth_method_choice_screen.dart';
import 'auth_registration_screen.dart';
import 'forgot_password_screen.dart';

class AuthLoginScreen extends StatefulWidget {
  const AuthLoginScreen({required this.role, required this.method, super.key});

  final AuthAccountRole role;
  final AuthMethod method;

  @override
  State<AuthLoginScreen> createState() => _AuthLoginScreenState();
}

class _AuthLoginScreenState extends State<AuthLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  bool get _usesEmail => widget.method == AuthMethod.email;

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _openForgotPassword() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ForgotPasswordScreen(role: widget.role),
      ),
    );
  }

  void _openRegistrationChoice() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthMethodChoiceScreen(
          title: widget.role == AuthAccountRole.clinic
              ? 'Create your clinic account'
              : 'Create your patient account',
          onEmailSelected: () => _openRegistration(AuthMethod.email),
          onPhoneSelected: () => _openRegistration(AuthMethod.phone),
        ),
      ),
    );
  }

  void _openRegistration(AuthMethod method) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AuthRegistrationScreen(role: widget.role, method: method),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accountType = widget.role.label.toLowerCase();
    return AuthPageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeading(
            title: widget.role.loginLabel,
            subtitle: 'Sign in to your $accountType account.',
          ),
          const SizedBox(height: 20),
          AuthFormCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_usesEmail) ...[
                    AuthTextFormField(
                      controller: _emailController,
                      label: 'Email Address',
                      icon: Icons.mail_outline_rounded,
                      validator: AuthValidators.email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                    ),
                    const SizedBox(height: 14),
                    AuthPasswordFormField(
                      controller: _passwordController,
                      label: 'Password',
                      textInputAction: TextInputAction.done,
                      validator: (value) =>
                          AuthValidators.required(value, 'Password'),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _openForgotPassword,
                        style: TextButton.styleFrom(
                          foregroundColor: AuthPalette.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 8,
                          ),
                        ),
                        child: const Text('Forgot Password?'),
                      ),
                    ),
                  ] else
                    AuthTextFormField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      icon: Icons.phone_outlined,
                      validator: (value) =>
                          AuthValidators.phone(value, 'Phone number'),
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.telephoneNumber],
                    ),
                  const SizedBox(height: 7),
                  AuthPrimaryButton(
                    label: 'Login',
                    onPressed: () => _formKey.currentState?.validate(),
                    icon: Icons.login_rounded,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AuthInlineLink(
            prompt: 'New to Nexly?',
            label: widget.role.registrationLabel,
            onPressed: _openRegistrationChoice,
          ),
          const SizedBox(height: 5),
          Text(
            '${widget.role.label} account',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AuthPalette.muted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
