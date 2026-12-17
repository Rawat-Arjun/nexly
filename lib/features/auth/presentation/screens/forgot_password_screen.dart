import 'package:flutter/material.dart';

import '../models/auth_account_role.dart';
import '../../domain/errors/auth_failure.dart';
import '../auth_service_scope.dart';
import '../widgets/auth_components.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({required this.role, super.key});

  final AuthAccountRole role;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendResetEmail() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _successMessage = null;
    });
    try {
      await AuthServiceScope.of(
        context,
      ).sendPasswordResetEmail(_emailController.text);
      if (mounted) {
        setState(
          () => _successMessage =
              'If an account exists for this email, a reset link has been sent.',
        );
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
    return AuthPageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeading(
            title: 'Forgot your password?',
            subtitle:
                'Enter your email address to request a password reset for your '
                '${widget.role.label.toLowerCase()} account.',
          ),
          const SizedBox(height: 20),
          AuthFormCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AuthTextFormField(
                    controller: _emailController,
                    label: 'Email Address',
                    icon: Icons.mail_outline_rounded,
                    validator: AuthValidators.email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.email],
                  ),
                  if (_errorMessage case final message?) ...[
                    const SizedBox(height: 12),
                    AuthFeedbackMessage(message: message),
                  ],
                  if (_successMessage case final message?) ...[
                    const SizedBox(height: 12),
                    AuthFeedbackMessage(message: message, isError: false),
                  ],
                  const SizedBox(height: 20),
                  AuthPrimaryButton(
                    label: _isSubmitting ? 'Sending...' : 'Send Reset Link',
                    onPressed: _isSubmitting ? null : _sendResetEmail,
                    icon: Icons.mark_email_read_outlined,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
