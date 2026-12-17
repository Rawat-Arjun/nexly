import 'package:flutter/material.dart';

import '../../domain/errors/auth_failure.dart';
import '../auth_session_scope.dart';
import '../widgets/auth_components.dart';

class ProfileStatusScreen extends StatefulWidget {
  const ProfileStatusScreen({
    required this.title,
    required this.message,
    required this.showRetry,
    super.key,
  });

  final String title;
  final String message;
  final bool showRetry;

  @override
  State<ProfileStatusScreen> createState() => _ProfileStatusScreenState();
}

class _ProfileStatusScreenState extends State<ProfileStatusScreen> {
  String? _errorMessage;
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    setState(() {
      _isSigningOut = true;
      _errorMessage = null;
    });
    try {
      await AuthSessionScope.of(context).signOut();
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() => _errorMessage = failure.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AuthSessionScope.of(context);
    return AuthPageFrame(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeading(title: widget.title, subtitle: widget.message),
          if (_errorMessage case final message?) ...[
            const SizedBox(height: 16),
            AuthFeedbackMessage(message: message),
          ],
          const SizedBox(height: 24),
          if (widget.showRetry)
            AuthPrimaryButton(
              label: 'Retry',
              onPressed: controller.user == null
                  ? null
                  : controller.retryProfileLoad,
              icon: Icons.refresh_rounded,
            ),
          if (widget.showRetry) const SizedBox(height: 12),
          AuthOutlinedButton(
            label: _isSigningOut ? 'Signing out...' : 'Sign out',
            onPressed: _isSigningOut ? null : _signOut,
          ),
        ],
      ),
    );
  }
}
