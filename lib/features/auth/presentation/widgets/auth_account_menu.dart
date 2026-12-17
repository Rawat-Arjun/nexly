import 'package:flutter/material.dart';

import '../../domain/errors/auth_failure.dart';
import '../auth_session_scope.dart';

class AuthAccountMenu extends StatelessWidget {
  const AuthAccountMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Account options',
      onSelected: (value) async {
        if (value != 'sign_out') {
          return;
        }
        try {
          await AuthSessionScope.of(context).signOut();
        } on AuthFailure catch (failure) {
          if (context.mounted) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(failure.message)));
          }
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem<String>(value: 'sign_out', child: Text('Sign out')),
      ],
      child: const CircleAvatar(
        radius: 19,
        backgroundColor: Color(0xFFE0EFEB),
        child: Text(
          'AS',
          style: TextStyle(
            color: Color(0xFF126E61),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
