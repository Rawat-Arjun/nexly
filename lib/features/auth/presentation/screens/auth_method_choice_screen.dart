import 'package:flutter/material.dart';

import '../widgets/auth_components.dart';

class AuthMethodChoiceScreen extends StatelessWidget {
  const AuthMethodChoiceScreen({
    required this.title,
    required this.onEmailSelected,
    required this.onPhoneSelected,
    super.key,
  });

  final String title;
  final VoidCallback onEmailSelected;
  final VoidCallback onPhoneSelected;

  @override
  Widget build(BuildContext context) {
    return AuthPageFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AuthHeading(title: title),
          const SizedBox(height: 27),
          AuthMethodChoiceButton(
            label: 'Continue with Email',
            icon: Icons.mail_outline_rounded,
            onPressed: onEmailSelected,
          ),
          const SizedBox(height: 19),
          const AuthOrDivider(),
          const SizedBox(height: 19),
          AuthMethodChoiceButton(
            label: 'Continue with Phone',
            icon: Icons.phone_outlined,
            onPressed: onPhoneSelected,
          ),
        ],
      ),
    );
  }
}
