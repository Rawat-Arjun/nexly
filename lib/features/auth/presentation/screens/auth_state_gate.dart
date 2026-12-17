import 'package:flutter/material.dart';

import '../../domain/entities/user_profile.dart';
import '../../presentation/auth_session_controller.dart';
import '../../presentation/models/auth_session_state.dart';
import '../widgets/auth_components.dart';
import 'auth_welcome_screen.dart';
import 'profile_status_screen.dart';
import '../../../clinic/domain/repositories/clinic_management_repository.dart';
import '../../../clinic/presentation/screens/clinic_navigation_shell.dart';
import '../../../patient/domain/repositories/patient_clinic_repository.dart';
import '../../../patient/domain/repositories/patient_queue_repository.dart';
import '../../../patient/presentation/screens/patient_navigation_shell.dart';

class AuthStateGate extends StatefulWidget {
  const AuthStateGate({
    required this.controller,
    required this.clinicRepository,
    required this.queueRepository,
    required this.clinicManagementRepository,
    super.key,
  });

  final AuthSessionController controller;
  final PatientClinicRepository clinicRepository;
  final PatientQueueRepository queueRepository;
  final ClinicManagementRepository clinicManagementRepository;

  @override
  State<AuthStateGate> createState() => _AuthStateGateState();
}

class _AuthStateGateState extends State<AuthStateGate> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleSessionChange);
  }

  @override
  void didUpdateWidget(AuthStateGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleSessionChange);
      widget.controller.addListener(_handleSessionChange);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleSessionChange);
    super.dispose();
  }

  void _handleSessionChange() {
    if (widget.controller.user == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Navigator.of(
          context,
          rootNavigator: true,
        ).popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) => _buildState(widget.controller.state),
    );
  }

  Widget _buildState(AuthSessionState state) => switch (state) {
    AuthSessionRestoring() => const Scaffold(
      body: Center(
        child: CircularProgressIndicator(color: AuthPalette.primary),
      ),
    ),
    AuthSessionSignedOut() => const AuthWelcomeScreen(),
    AuthSessionProfileMissing() => const ProfileStatusScreen(
      title: 'Profile setup required',
      message:
          'We could not find a profile for this account, so we cannot safely '
          'determine your role. Retry or sign out and contact support.',
      showRetry: true,
    ),
    AuthSessionFailure(:final message) => ProfileStatusScreen(
      title: 'Unable to load your account',
      message: message,
      showRetry: widget.controller.user != null,
    ),
    AuthSessionProfileReady(:final profile) => _profileHome(profile),
  };

  Widget _profileHome(UserProfile profile) {
    if (profile.clinicOwnerApprovalStatus ==
        ClinicOwnerApprovalStatus.pending) {
      return const ProfileStatusScreen(
        title: 'Clinic request pending',
        message:
            'Your clinic-owner request is awaiting approval. Clinic access '
            'will remain unavailable until it is approved.',
        showRetry: false,
      );
    }
    if (profile.clinicOwnerApprovalStatus ==
        ClinicOwnerApprovalStatus.rejected) {
      return const ProfileStatusScreen(
        title: 'Clinic request not approved',
        message:
            'Your clinic-owner request was not approved. Contact support if '
            'you believe this is a mistake.',
        showRetry: false,
      );
    }
    if (profile.role == UserRole.patient) {
      return PatientNavigationShell(
        clinicRepository: widget.clinicRepository,
        queueRepository: widget.queueRepository,
      );
    }
    if (profile.role == UserRole.clinicOwner &&
        profile.clinicOwnerApprovalStatus ==
            ClinicOwnerApprovalStatus.approved) {
      return ClinicNavigationShell(
        repository: widget.clinicManagementRepository,
      );
    }
    return const ProfileStatusScreen(
      title: 'Account status unavailable',
      message:
          'Your account profile has an unsupported role or approval status. '
          'Please retry or contact support.',
      showRetry: true,
    );
  }
}
