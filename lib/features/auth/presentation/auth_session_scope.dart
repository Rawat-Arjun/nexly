import 'package:flutter/widgets.dart';

import 'auth_session_controller.dart';

class AuthSessionScope extends InheritedNotifier<AuthSessionController> {
  const AuthSessionScope({
    required AuthSessionController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static AuthSessionController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AuthSessionScope>();
    assert(scope != null, 'AuthSessionScope is missing above this context.');
    return scope!.notifier!;
  }
}
