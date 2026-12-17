import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/auth_user.dart';
import '../../domain/entities/phone_verification_result.dart';
import '../../domain/errors/auth_failure.dart';
import '../../domain/services/auth_service.dart';

class FirebaseAuthService implements AuthService {
  FirebaseAuthService(this._firebaseAuth);

  final FirebaseAuth _firebaseAuth;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _firebaseAuth.authStateChanges().map(_mapUser);

  @override
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _run(
      () => _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
  }

  @override
  Future<AuthUser> registerWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _run(
      () => _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      ),
    );
    return _requireUser(credential.user);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      if (error.code == 'user-not-found') {
        return;
      }
      throw AuthFailure.fromCode(error.code);
    }
  }

  @override
  Future<PhoneVerificationResult> sendPhoneVerificationCode({
    required String phoneNumber,
    int? forceResendingToken,
  }) {
    final normalizedPhoneNumber = _normalizePhoneNumber(phoneNumber);
    final completer = Completer<PhoneVerificationResult>();

    unawaited(
      _firebaseAuth
          .verifyPhoneNumber(
            phoneNumber: normalizedPhoneNumber,
            timeout: const Duration(seconds: 60),
            forceResendingToken: forceResendingToken,
            verificationCompleted: (credential) async {
              try {
                await _run(
                  () => _firebaseAuth.signInWithCredential(credential),
                );
                if (!completer.isCompleted) {
                  completer.complete(
                    const PhoneVerificationAutomaticallyCompleted(),
                  );
                }
              } on AuthFailure catch (failure) {
                if (!completer.isCompleted) {
                  completer.completeError(failure);
                }
              }
            },
            verificationFailed: (error) {
              if (!completer.isCompleted) {
                completer.completeError(AuthFailure.fromCode(error.code));
              }
            },
            codeSent: (verificationId, resendToken) {
              if (!completer.isCompleted) {
                completer.complete(
                  PhoneVerificationCodeSent(
                    verificationId: verificationId,
                    resendToken: resendToken,
                  ),
                );
              }
            },
            codeAutoRetrievalTimeout: (_) {
              if (!completer.isCompleted) {
                completer.completeError(
                  const AuthFailure(
                    'Verification timed out. Request a new code and try again.',
                  ),
                );
              }
            },
          )
          .catchError((Object error, StackTrace stackTrace) {
            if (completer.isCompleted) {
              return;
            }
            if (error is FirebaseAuthException) {
              completer.completeError(
                AuthFailure.fromCode(error.code),
                stackTrace,
              );
            } else {
              completer.completeError(error, stackTrace);
            }
          }),
    );

    return completer.future;
  }

  @override
  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    final userCredential = await _run(
      () => _firebaseAuth.signInWithCredential(credential),
    );
    return _requireUser(userCredential.user);
  }

  @override
  Future<String> getIdToken({bool forceRefresh = false}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw const AuthFailure(
        'Your sign-in session has ended. Please sign in again.',
      );
    }

    try {
      final token = await user.getIdToken(forceRefresh);
      if (token == null || token.isEmpty) {
        throw const AuthFailure('Unable to verify your sign-in session.');
      }
      return token;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure.fromCode(error.code);
    }
  }

  @override
  Future<void> signOut() => _run(_firebaseAuth.signOut);

  Future<T> _run<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure.fromCode(error.code);
    }
  }

  static AuthUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }
    return AuthUser(
      id: user.uid,
      email: user.email,
      phoneNumber: user.phoneNumber,
    );
  }

  static AuthUser _requireUser(User? user) {
    final mappedUser = _mapUser(user);
    if (mappedUser == null) {
      throw const AuthFailure('Firebase did not return a signed-in user.');
    }
    return mappedUser;
  }

  static String _normalizePhoneNumber(String phoneNumber) {
    final normalized = phoneNumber.replaceAll(RegExp(r'[\s().-]'), '');
    if (!RegExp(r'^\+[1-9]\d{9,14}$').hasMatch(normalized)) {
      throw const AuthFailure(
        'Enter a phone number in international format, including its country '
        'code (starting with +).',
      );
    }
    return normalized;
  }
}
