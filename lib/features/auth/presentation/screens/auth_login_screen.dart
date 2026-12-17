import 'package:flutter/material.dart';

import '../models/auth_account_role.dart';
import '../../domain/entities/phone_verification_result.dart';
import '../../domain/errors/auth_failure.dart';
import '../auth_session_scope.dart';
import '../auth_service_scope.dart';
import '../widgets/auth_components.dart';
import 'auth_method_choice_screen.dart';
import 'auth_registration_screen.dart';
import 'forgot_password_screen.dart';
import 'phone_verification_screen.dart';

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

  bool _isSubmitting = false;
  String? _errorMessage;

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

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (_usesEmail) {
        await AuthSessionScope.of(context).signInWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        final result = await AuthServiceScope.of(
          context,
        ).sendPhoneVerificationCode(phoneNumber: _phoneController.text);
        if (!mounted) {
          return;
        }
        if (result case PhoneVerificationCodeSent()) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PhoneVerificationScreen(
                phoneNumber: _phoneController.text.trim(),
                session: result,
              ),
            ),
          );
        }
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() => _errorMessage = failure.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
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
                  if (_errorMessage case final message?) ...[
                    const SizedBox(height: 8),
                    AuthFeedbackMessage(message: message),
                  ],
                  const SizedBox(height: 7),
                  AuthPrimaryButton(
                    label: _isSubmitting ? 'Please wait...' : 'Login',
                    onPressed: _isSubmitting ? null : _submit,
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
