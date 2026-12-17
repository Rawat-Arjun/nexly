import 'package:flutter/material.dart';

import '../models/auth_account_role.dart';
import '../../domain/entities/phone_verification_result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/errors/auth_failure.dart';
import '../auth_session_scope.dart';
import '../widgets/auth_components.dart';
import 'auth_login_screen.dart';
import 'auth_method_choice_screen.dart';
import 'phone_verification_screen.dart';

class AuthRegistrationScreen extends StatefulWidget {
  const AuthRegistrationScreen({
    required this.role,
    required this.method,
    super.key,
  });

  final AuthAccountRole role;
  final AuthMethod method;

  @override
  State<AuthRegistrationScreen> createState() => _AuthRegistrationScreenState();
}

class _AuthRegistrationScreenState extends State<AuthRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _clinicNameController = TextEditingController();
  final _clinicAddressController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isClinic => widget.role == AuthAccountRole.clinic;
  bool get _usesEmail => widget.method == AuthMethod.email;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _clinicNameController.dispose();
    _clinicAddressController.dispose();
    super.dispose();
  }

  void _validateForm() {
    _submit();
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
      final registration = UserProfileRegistration(
        name: _nameController.text.trim(),
        requestedRole: _isClinic
            ? RequestedUserRole.clinicOwner
            : RequestedUserRole.patient,
      );
      if (_usesEmail) {
        await AuthSessionScope.of(context).registerWithEmail(
          email: _emailController.text,
          password: _passwordController.text,
          registration: registration,
        );
      } else {
        final result = await AuthSessionScope.of(context)
            .sendPhoneRegistrationCode(
              phoneNumber: _phoneController.text,
              registration: registration,
            );
        if (!mounted) {
          return;
        }
        if (result case PhoneVerificationCodeSent()) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PhoneVerificationScreen(
                phoneNumber: _phoneController.text.trim(),
                session: result,
                registration: registration,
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

  void _openLoginChoice() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthMethodChoiceScreen(
          title: widget.role.loginLabel,
          onEmailSelected: () => _openLogin(AuthMethod.email),
          onPhoneSelected: () => _openLogin(AuthMethod.phone),
        ),
      ),
    );
  }

  void _openLogin(AuthMethod method) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AuthLoginScreen(role: widget.role, method: method),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isClinic
        ? 'Create your clinic account'
        : 'Create your patient account';
    return AuthPageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeading(
            title: title,
            subtitle: _usesEmail
                ? 'Register with email.'
                : 'Register with phone.',
          ),
          const SizedBox(height: 20),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isClinic) ...[
                  const AuthSectionHeading(
                    title: 'Owner and clinic details',
                    subtitle: 'Only the essential information to get started.',
                  ),
                  const SizedBox(height: 13),
                ],
                AuthTextFormField(
                  controller: _nameController,
                  label: _isClinic ? 'Owner Name' : 'Name',
                  icon: Icons.person_outline_rounded,
                  validator: (value) => AuthValidators.required(
                    value,
                    _isClinic ? 'Owner name' : 'Name',
                  ),
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                ),
                if (_isClinic) ...[
                  const SizedBox(height: 13),
                  AuthTextFormField(
                    controller: _clinicNameController,
                    label: 'Clinic Name',
                    icon: Icons.local_hospital_outlined,
                    validator: (value) =>
                        AuthValidators.required(value, 'Clinic name'),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 13),
                  AuthTextFormField(
                    controller: _clinicAddressController,
                    label: 'Clinic Address',
                    icon: Icons.location_on_outlined,
                    validator: (value) =>
                        AuthValidators.required(value, 'Clinic address'),
                    textInputAction: TextInputAction.next,
                  ),
                ],
                const SizedBox(height: 13),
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
                  const SizedBox(height: 13),
                  AuthPasswordFormField(
                    controller: _passwordController,
                    label: 'Password',
                    validator: AuthValidators.password,
                  ),
                  const SizedBox(height: 13),
                  AuthPasswordFormField(
                    controller: _confirmPasswordController,
                    label: 'Confirm Password',
                    textInputAction: TextInputAction.done,
                    validator: (value) => AuthValidators.confirmPassword(
                      value,
                      _passwordController.text,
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
                  const SizedBox(height: 12),
                  AuthFeedbackMessage(message: message),
                ],
                const SizedBox(height: 20),
                AuthPrimaryButton(
                  label: _isSubmitting ? 'Please wait...' : 'Register',
                  onPressed: _isSubmitting ? null : _validateForm,
                  icon: Icons.arrow_forward_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          AuthInlineLink(
            prompt: 'Already have an account?',
            label: widget.role.loginLabel,
            onPressed: _openLoginChoice,
          ),
        ],
      ),
    );
  }
}
