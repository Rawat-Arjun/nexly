import 'package:flutter/material.dart';

import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/auth_session_scope.dart';
import '../../../auth/presentation/models/auth_session_state.dart';
import '../../domain/entities/clinic_owner_clinic.dart';
import '../clinic_workspace_controller.dart';
import '../widgets/clinic_workspace_widgets.dart';

class ClinicProfileScreen extends StatelessWidget {
  const ClinicProfileScreen({
    required this.workspace,
    required this.clinic,
    required this.onOpenDashboard,
    super.key,
  });

  final ClinicWorkspaceController workspace;
  final ClinicOwnerClinic? clinic;
  final VoidCallback onOpenDashboard;

  @override
  Widget build(BuildContext context) {
    final controller = AuthSessionScope.of(context);
    final state = controller.state;

    return switch (state) {
      AuthSessionRestoring() => const _ProfileStatus(
        title: 'Restoring your account',
        message: 'Your authenticated profile is being restored.',
        loading: true,
      ),
      AuthSessionProfileReady(:final profile) => _ProfileDetails(
        profile: profile,
        workspace: workspace,
        clinic: clinic,
        onOpenDashboard: onOpenDashboard,
      ),
      AuthSessionFailure(:final message) => _ProfileStatus(
        title: 'Profile unavailable',
        message: message,
        onRetry: controller.retryProfileLoad,
      ),
      AuthSessionProfileMissing() => _ProfileStatus(
        title: 'Profile not found',
        message:
            'The backend did not return a profile for this account. Retry '
            'the request or sign out and contact support.',
        onRetry: controller.retryProfileLoad,
      ),
      AuthSessionSignedOut() => const _ProfileStatus(
        title: 'You are signed out',
        message: 'Sign in again to view your account information.',
      ),
    };
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({
    required this.profile,
    required this.workspace,
    required this.clinic,
    required this.onOpenDashboard,
  });

  final UserProfile profile;
  final ClinicWorkspaceController workspace;
  final ClinicOwnerClinic? clinic;
  final VoidCallback onOpenDashboard;

  @override
  Widget build(BuildContext context) {
    final authController = AuthSessionScope.of(context);
    final role = switch (profile.role) {
      UserRole.patient => 'Patient',
      UserRole.clinicOwner => 'Clinic owner',
    };
    final approvalStatus = switch (profile.clinicOwnerApprovalStatus) {
      ClinicOwnerApprovalStatus.notRequested => 'Not requested',
      ClinicOwnerApprovalStatus.pending => 'Pending',
      ClinicOwnerApprovalStatus.approved => 'Approved',
      ClinicOwnerApprovalStatus.rejected => 'Rejected',
    };

    return ClinicWorkspaceScaffold(
      onRefresh: () async {
        await workspace.refreshClinics();
        await authController.retryProfileLoad();
      },
      children: [
        const ClinicPageHeader(
          eyebrow: 'Account settings',
          title: 'Clinic profile',
          subtitle:
              'Your authenticated account, registered clinic, and access status.',
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 17),
        _OwnerSummaryCard(
          name: profile.name,
          role: role,
          approvalStatus: approvalStatus,
        ),
        const SizedBox(height: 22),
        const ClinicSectionHeading(
          title: 'Account details',
          subtitle: 'Information from your authenticated backend profile',
        ),
        const SizedBox(height: 10),
        _AccountDetailsCard(
          email: _optionalValue(profile.email),
          phone: _optionalValue(profile.phone),
        ),
        const SizedBox(height: 22),
        const ClinicSectionHeading(
          title: 'Clinic details',
          subtitle: 'Manage the fields supported by the clinic API',
        ),
        const SizedBox(height: 10),
        if (workspace.isLoading)
          const ClinicLoadingSkeleton()
        else if (workspace.errorMessage case final message?)
          ClinicErrorCard(message: message, onRetry: workspace.refreshClinics)
        else if (clinic == null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ClinicUnavailableCard(
                heading: 'No clinic is linked to this account',
                message:
                    'The authenticated clinic lookup returned no clinic '
                    'associated with this owner account.',
                nextStep:
                    'Register your clinic from the Dashboard tab. If you '
                    'already have a clinic, contact support to confirm its '
                    'owner association.',
                icon: Icons.domain_disabled_outlined,
              ),
              const SizedBox(height: 11),
              OutlinedButton.icon(
                onPressed: onOpenDashboard,
                icon: const Icon(Icons.dashboard_outlined),
                label: const Text('Open dashboard'),
              ),
            ],
          )
        else ...[
          ClinicSelectionCard(
            clinics: workspace.clinics,
            selectedClinic: clinic!,
            onSelected: workspace.selectClinic,
          ),
          const SizedBox(height: 11),
          ClinicDetailsForm(
            key: ValueKey(
              '${clinic!.id}_${clinic!.name}_${clinic!.city}_'
              '${clinic!.averageConsultationTime}',
            ),
            clinic: clinic,
            onSubmit:
                ({
                  required name,
                  required city,
                  required averageConsultationTime,
                }) async {
                  await workspace.updateClinic(
                    name: name,
                    city: city,
                    averageConsultationTime: averageConsultationTime,
                  );
                },
          ),
          const SizedBox(height: 10),
          const ClinicUnavailableCard(
            heading: 'Additional clinic fields are not supported',
            message:
                'The current backend clinic contract includes name, city, '
                'consultation time, and active status only. Street address, '
                'phone, and contact editing are not available.',
            nextStep:
                'Those details require backend schema and API support before '
                'they can be displayed or edited.',
            icon: Icons.info_outline_rounded,
          ),
        ],
      ],
    );
  }

  static String _optionalValue(String? value) =>
      value == null || value.trim().isEmpty ? 'Not provided' : value;
}

class _OwnerSummaryCard extends StatelessWidget {
  const _OwnerSummaryCard({
    required this.name,
    required this.role,
    required this.approvalStatus,
  });

  final String name;
  final String role;
  final String approvalStatus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ClinicColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08163B34),
            blurRadius: 16,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 29,
            backgroundColor: ClinicColors.mint,
            child: Text(
              _initials(name),
              style: const TextStyle(
                color: ClinicColors.deep,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ClinicColors.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: const TextStyle(
                    color: ClinicColors.muted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 9),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: ClinicColors.mint,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    'ACCESS: ${approvalStatus.toUpperCase()}',
                    style: const TextStyle(
                      color: ClinicColors.deep,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty);
    final initials = words.take(2).map((word) => word[0].toUpperCase()).join();
    return initials.isEmpty ? '?' : initials;
  }
}

class _AccountDetailsCard extends StatelessWidget {
  const _AccountDetailsCard({required this.email, required this.phone});

  final String email;
  final String phone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: ClinicColors.line),
      ),
      child: Column(
        children: [
          ClinicInfoRow(
            icon: Icons.alternate_email_rounded,
            label: 'Email address',
            value: email,
          ),
          const Divider(height: 1, color: ClinicColors.line),
          ClinicInfoRow(
            icon: Icons.phone_outlined,
            label: 'Phone number',
            value: phone,
          ),
        ],
      ),
    );
  }
}

class _ProfileStatus extends StatelessWidget {
  const _ProfileStatus({
    required this.title,
    required this.message,
    this.onRetry,
    this.loading = false,
  });

  final String title;
  final String message;
  final Future<void> Function()? onRetry;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ClinicWorkspaceScaffold(
      children: [
        ClinicPageHeader(
          eyebrow: 'Account settings',
          title: title,
          subtitle: message,
          icon: Icons.person_outline_rounded,
        ),
        const SizedBox(height: 18),
        if (loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(color: ClinicColors.primary),
            ),
          )
        else if (onRetry != null)
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry profile'),
          ),
      ],
    );
  }
}
