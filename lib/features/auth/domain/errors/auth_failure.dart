class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  factory AuthFailure.fromCode(String code) {
    final message = switch (code) {
      'invalid-email' => 'Enter a valid email address.',
      'email-already-in-use' => 'An account already exists for this email.',
      'weak-password' => 'Choose a stronger password.',
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' => 'The email or password is incorrect.',
      'user-disabled' => 'This account has been disabled.',
      'network-request-failed' =>
        'A network error occurred. Check your connection and try again.',
      'too-many-requests' =>
        'There have been too many attempts. Wait a little and try again.',
      'invalid-phone-number' =>
        'Enter a valid phone number with its country code.',
      'invalid-verification-code' =>
        'That verification code is incorrect. Try again.',
      'session-expired' || 'invalid-verification-id' =>
        'That verification code has expired. Request a new one.',
      'operation-not-allowed' =>
        'This sign-in method is not enabled in Firebase Console.',
      'quota-exceeded' =>
        'The verification service is temporarily unavailable. Try again later.',
      _ => 'Authentication failed. Please try again.',
    };
    return AuthFailure(message);
  }

  @override
  String toString() => message;
}
