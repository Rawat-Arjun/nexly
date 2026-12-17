import '../../domain/entities/auth_user.dart';
import '../../domain/entities/user_profile.dart';

sealed class AuthSessionState {
  const AuthSessionState();
}

class AuthSessionRestoring extends AuthSessionState {
  const AuthSessionRestoring();
}

class AuthSessionSignedOut extends AuthSessionState {
  const AuthSessionSignedOut();
}

class AuthSessionProfileReady extends AuthSessionState {
  const AuthSessionProfileReady({required this.user, required this.profile});

  final AuthUser user;
  final UserProfile profile;
}

class AuthSessionProfileMissing extends AuthSessionState {
  const AuthSessionProfileMissing(this.user);

  final AuthUser user;
}

class AuthSessionFailure extends AuthSessionState {
  const AuthSessionFailure({this.user, required this.message});

  final AuthUser? user;
  final String message;
}
