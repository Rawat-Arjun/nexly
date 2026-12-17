import 'package:flutter/widgets.dart';

import '../domain/services/auth_service.dart';

class AuthServiceScope extends InheritedWidget {
  const AuthServiceScope({
    required this.authService,
    required super.child,
    super.key,
  });

  final AuthService authService;

  static AuthService of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AuthServiceScope>();
    assert(scope != null, 'AuthServiceScope is missing above this context.');
    return scope!.authService;
  }

  @override
  bool updateShouldNotify(AuthServiceScope oldWidget) {
    return authService != oldWidget.authService;
  }
}
