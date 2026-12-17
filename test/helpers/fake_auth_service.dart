import 'dart:async';

import 'package:nexly/features/auth/domain/entities/auth_user.dart';
import 'package:nexly/features/auth/domain/entities/phone_verification_result.dart';
import 'package:nexly/features/auth/domain/errors/auth_failure.dart';
import 'package:nexly/features/auth/domain/services/auth_service.dart';

class FakeAuthService implements AuthService {
  FakeAuthService({AuthUser? initialUser}) : _currentUser = initialUser;

  final _authChanges = StreamController<AuthUser?>.broadcast();
  AuthUser? _currentUser;

  String? registeredEmail;
  String? signedInEmail;
  String? resetEmail;
  String? lastPhoneNumber;
  int phoneCodeRequests = 0;
  int phoneCodeVerifications = 0;
  final List<bool> tokenRefreshRequests = [];

  @override
  Stream<AuthUser?> get authStateChanges async* {
    yield _currentUser;
    yield* _authChanges.stream;
  }

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signedInEmail = email.trim();
    _publish(AuthUser(id: 'test-user', email: signedInEmail));
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String email,
    required String password,
  }) async {
    registeredEmail = email.trim();
    final user = AuthUser(id: 'test-user', email: registeredEmail);
    _publish(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    resetEmail = email.trim();
  }

  @override
  Future<PhoneVerificationResult> sendPhoneVerificationCode({
    required String phoneNumber,
    int? forceResendingToken,
  }) async {
    lastPhoneNumber = phoneNumber;
    phoneCodeRequests++;
    return PhoneVerificationCodeSent(
      verificationId: 'test-verification-$phoneCodeRequests',
      resendToken: 1,
    );
  }

  @override
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    phoneCodeVerifications++;
    if (smsCode != '123456') {
      throw AuthFailure.fromCode('invalid-verification-code');
    }
    final user = AuthUser(id: 'test-phone-user', phoneNumber: lastPhoneNumber);
    _publish(user);
    return user;
  }

  @override
  Future<String> getIdToken({bool forceRefresh = false}) async {
    tokenRefreshRequests.add(forceRefresh);
    return forceRefresh ? 'refreshed-test-token' : 'test-token';
  }

  @override
  Future<void> signOut() async {
    _publish(null);
  }

  void _publish(AuthUser? user) {
    _currentUser = user;
    _authChanges.add(user);
  }

  Future<void> dispose() => _authChanges.close();
}
