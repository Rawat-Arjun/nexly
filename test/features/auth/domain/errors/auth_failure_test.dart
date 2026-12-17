import 'package:flutter_test/flutter_test.dart';
import 'package:nexly/features/auth/domain/errors/auth_failure.dart';

void main() {
  group('AuthFailure.fromCode', () {
    test('gives a consistent message for invalid login credentials', () {
      expect(
        AuthFailure.fromCode('wrong-password').message,
        AuthFailure.fromCode('user-not-found').message,
      );
      expect(
        AuthFailure.fromCode('invalid-credential').message,
        AuthFailure.fromCode('wrong-password').message,
      );
    });

    test('describes common email registration and network errors', () {
      expect(
        AuthFailure.fromCode('email-already-in-use').message,
        contains('already exists'),
      );
      expect(
        AuthFailure.fromCode('weak-password').message,
        contains('stronger password'),
      );
      expect(
        AuthFailure.fromCode('invalid-email').message,
        contains('valid email'),
      );
      expect(
        AuthFailure.fromCode('network-request-failed').message,
        contains('network error'),
      );
    });

    test('distinguishes invalid and expired phone verification codes', () {
      expect(
        AuthFailure.fromCode('invalid-verification-code').message,
        contains('incorrect'),
      );
      expect(
        AuthFailure.fromCode('session-expired').message,
        contains('expired'),
      );
    });
  });
}
