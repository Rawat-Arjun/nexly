import 'package:flutter/material.dart';

import '../../domain/entities/phone_verification_result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/errors/auth_failure.dart';
import '../auth_session_controller.dart';
import '../auth_session_scope.dart';
import '../auth_service_scope.dart';
import '../widgets/auth_components.dart';

class PhoneVerificationScreen extends StatefulWidget {
  const PhoneVerificationScreen({
    required this.phoneNumber,
    required this.session,
    this.registration,
    super.key,
  });

  final String phoneNumber;
  final PhoneVerificationCodeSent session;
  final UserProfileRegistration? registration;

  @override
  State<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState extends State<PhoneVerificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  late PhoneVerificationCodeSent _session;
  bool _isSubmitting = false;
  bool _isResending = false;
  String? _errorMessage;
  String? _noticeMessage;
  AuthSessionController? _sessionController;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sessionController = AuthSessionScope.of(context);
  }

  @override
  void dispose() {
    if (widget.registration != null) {
      _sessionController?.cancelPendingRegistration();
    }
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    try {
      await AuthSessionScope.of(context).verifyPhoneCode(
        verificationId: _session.verificationId,
        smsCode: _codeController.text,
        registration: widget.registration,
      );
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

  Future<void> _resendCode() async {
    setState(() {
      _isResending = true;
      _errorMessage = null;
      _noticeMessage = null;
    });
    try {
      final result = await AuthServiceScope.of(context)
          .sendPhoneVerificationCode(
            phoneNumber: widget.phoneNumber,
            forceResendingToken: _session.resendToken,
          );
      if (!mounted) {
        return;
      }
      if (result case PhoneVerificationCodeSent(
        :final verificationId,
        :final resendToken,
      )) {
        setState(() {
          _session = PhoneVerificationCodeSent(
            verificationId: verificationId,
            resendToken: resendToken,
          );
          _noticeMessage = 'A new verification code was sent.';
        });
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() => _errorMessage = failure.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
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
            title: 'Verify your phone',
            subtitle:
                'Enter the verification code sent to ${widget.phoneNumber}.',
          ),
          const SizedBox(height: 20),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthTextFormField(
                  controller: _codeController,
                  label: 'Verification Code',
                  icon: Icons.sms_outlined,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    final requiredError = AuthValidators.required(
                      value,
                      'Verification code',
                    );
                    if (requiredError != null) {
                      return requiredError;
                    }
                    if (!RegExp(r'^\d{6}$').hasMatch(value!.trim())) {
                      return 'Enter the 6-digit verification code.';
                    }
                    return null;
                  },
                ),
                if (_errorMessage case final message?) ...[
                  const SizedBox(height: 12),
                  AuthFeedbackMessage(message: message),
                ],
                if (_noticeMessage case final message?) ...[
                  const SizedBox(height: 12),
                  AuthFeedbackMessage(message: message, isError: false),
                ],
                const SizedBox(height: 18),
                AuthPrimaryButton(
                  label: _isSubmitting ? 'Verifying...' : 'Verify Code',
                  onPressed: _isSubmitting || _isResending ? null : _verifyCode,
                  icon: Icons.verified_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AuthOutlinedButton(
            label: _isResending ? 'Sending...' : 'Resend Code',
            onPressed: _isResending || _isSubmitting ? null : _resendCode,
          ),
        ],
      ),
    );
  }
}
