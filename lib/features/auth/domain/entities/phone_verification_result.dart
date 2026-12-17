sealed class PhoneVerificationResult {
  const PhoneVerificationResult();
}

class PhoneVerificationCodeSent extends PhoneVerificationResult {
  const PhoneVerificationCodeSent({
    required this.verificationId,
    required this.resendToken,
  });

  final String verificationId;
  final int? resendToken;
}

class PhoneVerificationAutomaticallyCompleted extends PhoneVerificationResult {
  const PhoneVerificationAutomaticallyCompleted();
}
