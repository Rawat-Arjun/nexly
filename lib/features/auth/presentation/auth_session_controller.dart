import 'dart:async';

import 'package:flutter/foundation.dart';

import '../domain/entities/auth_user.dart';
import '../domain/entities/phone_verification_result.dart';
import '../domain/entities/user_profile.dart';
import '../domain/errors/api_failure.dart';
import '../domain/errors/auth_failure.dart';
import '../domain/services/auth_service.dart';
import '../domain/services/user_profile_repository.dart';
import 'models/auth_session_state.dart';

class AuthSessionController extends ChangeNotifier {
  AuthSessionController({
    required this.authService,
    required this.profileRepository,
  }) {
    _authSubscription = authService.authStateChanges.listen(
      _handleAuthChange,
      onError: _handleAuthError,
    );
  }

  final AuthService authService;
  final UserProfileRepository profileRepository;
  final Map<String, UserProfileRegistration> _registrationDrafts = {};
  final Map<String, Future<UserProfile>> _profileCreations = {};

  StreamSubscription<AuthUser?>? _authSubscription;
  AuthSessionState _state = const AuthSessionRestoring();
  AuthUser? _user;
  UserProfileRegistration? _activeRegistrationDraft;
  int _generation = 0;
  bool _isDisposed = false;

  AuthSessionState get state => _state;
  AuthUser? get user => _user;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) => authService.signInWithEmail(email: email, password: password);

  Future<void> registerWithEmail({
    required String email,
    required String password,
    required UserProfileRegistration registration,
  }) async {
    _activeRegistrationDraft = registration;
    _setState(const AuthSessionRestoring());
    try {
      final user = await authService.registerWithEmail(
        email: email,
        password: password,
      );
      _user = user;
      _registrationDrafts[user.id] = registration;
      await _createProfileFor(user, registration, ++_generation);
    } catch (_) {
      if (_user == null) {
        _activeRegistrationDraft = null;
      }
      rethrow;
    }
  }

  Future<PhoneVerificationResult> sendPhoneRegistrationCode({
    required String phoneNumber,
    required UserProfileRegistration registration,
  }) async {
    _activeRegistrationDraft = registration;
    try {
      return await authService.sendPhoneVerificationCode(
        phoneNumber: phoneNumber,
      );
    } catch (_) {
      if (_user == null) {
        _activeRegistrationDraft = null;
      }
      rethrow;
    }
  }

  Future<void> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
    UserProfileRegistration? registration,
  }) async {
    if (registration != null) {
      _activeRegistrationDraft = registration;
    }
    final user = await authService.verifyPhoneCode(
      verificationId: verificationId,
      smsCode: smsCode,
    );
    _user = user;

    final profileRegistration =
        registration ??
        _registrationDrafts[user.id] ??
        _activeRegistrationDraft;
    if (profileRegistration != null) {
      _registrationDrafts[user.id] = profileRegistration;
      await _createProfileFor(user, profileRegistration, ++_generation);
    }
  }

  Future<void> sendPasswordResetEmail(String email) =>
      authService.sendPasswordResetEmail(email);

  Future<void> signOut() async {
    _activeRegistrationDraft = null;
    _registrationDrafts.clear();
    ++_generation;
    await authService.signOut();
  }

  void cancelPendingRegistration() {
    if (_user != null) {
      return;
    }
    _activeRegistrationDraft = null;
    ++_generation;
  }

  Future<void> retryProfileLoad() async {
    final user = _user;
    if (user == null) {
      return;
    }

    final generation = ++_generation;
    final registration = _registrationDrafts[user.id];
    if (registration != null) {
      await _createProfileFor(user, registration, generation);
    } else {
      await _loadProfile(user, generation);
    }
  }

  void _handleAuthChange(AuthUser? user) {
    final generation = ++_generation;
    _user = user;
    if (user == null) {
      _activeRegistrationDraft = null;
      _registrationDrafts.clear();
      _setState(const AuthSessionSignedOut());
      return;
    }

    final registration =
        _registrationDrafts[user.id] ?? _activeRegistrationDraft;
    if (registration != null) {
      _registrationDrafts[user.id] = registration;
      unawaited(_createProfileFor(user, registration, generation));
      return;
    }

    unawaited(_loadProfile(user, generation));
  }

  void _handleAuthError(Object error, StackTrace stackTrace) {
    _setState(
      AuthSessionFailure(user: _user, message: _friendlyMessage(error)),
    );
  }

  Future<void> _loadProfile(AuthUser user, int generation) async {
    _setState(const AuthSessionRestoring());
    try {
      final profile = await profileRepository.getMyProfile();
      if (_isCurrent(user, generation)) {
        _setState(AuthSessionProfileReady(user: user, profile: profile));
      }
    } on ApiFailure catch (failure) {
      if (!_isCurrent(user, generation)) {
        return;
      }
      if (failure.isNotFound) {
        _setState(AuthSessionProfileMissing(user));
      } else {
        _setState(AuthSessionFailure(user: user, message: failure.message));
      }
    } catch (error) {
      if (_isCurrent(user, generation)) {
        _setState(
          AuthSessionFailure(user: user, message: _friendlyMessage(error)),
        );
      }
    }
  }

  Future<void> _createProfileFor(
    AuthUser user,
    UserProfileRegistration registration,
    int generation,
  ) async {
    _setState(const AuthSessionRestoring());
    final creation = _profileCreations.putIfAbsent(
      user.id,
      () => _createProfileOrRetrieve(registration),
    );
    try {
      final profile = await creation;
      _registrationDrafts.remove(user.id);
      if (_activeRegistrationDraft == registration) {
        _activeRegistrationDraft = null;
      }
      if (_isCurrent(user, generation)) {
        _setState(AuthSessionProfileReady(user: user, profile: profile));
      }
    } catch (error) {
      if (_isCurrent(user, generation)) {
        _setState(
          AuthSessionFailure(user: user, message: _friendlyMessage(error)),
        );
      }
    } finally {
      if (identical(_profileCreations[user.id], creation)) {
        _profileCreations.remove(user.id);
      }
    }
  }

  Future<UserProfile> _createProfileOrRetrieve(
    UserProfileRegistration registration,
  ) async {
    try {
      return await profileRepository.createMyProfile(registration);
    } on ApiFailure catch (failure) {
      if (!failure.isConflict) {
        rethrow;
      }
      return profileRepository.getMyProfile();
    }
  }

  bool _isCurrent(AuthUser user, int generation) =>
      !_isDisposed && generation == _generation && _user?.id == user.id;

  String _friendlyMessage(Object error) => switch (error) {
    ApiFailure(:final message) => message,
    AuthFailure(:final message) => message,
    _ => 'Something went wrong while loading your account. Please try again.',
  };

  void _setState(AuthSessionState state) {
    if (_isDisposed) {
      return;
    }
    _state = state;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_authSubscription?.cancel());
    super.dispose();
  }
}
