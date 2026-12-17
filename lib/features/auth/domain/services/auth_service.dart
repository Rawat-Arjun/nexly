import '../entities/auth_user.dart';
import '../entities/phone_verification_result.dart';

abstract interface class AuthService {
  Stream<AuthUser?> get authStateChanges;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  });

  Future<AuthUser> registerWithEmail({
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<PhoneVerificationResult> sendPhoneVerificationCode({
    required String phoneNumber,
    int? forceResendingToken,
  });

  Future<AuthUser> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  });

  Future<String> getIdToken({bool forceRefresh = false});

  Future<void> signOut();
}
