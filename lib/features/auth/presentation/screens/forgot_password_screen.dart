import 'package:flutter/material.dart';

import '../models/auth_account_role.dart';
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

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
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
                  const SizedBox(height: 20),
                  AuthPrimaryButton(
                    label: 'Send Reset Link',
                    onPressed: () => _formKey.currentState?.validate(),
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
