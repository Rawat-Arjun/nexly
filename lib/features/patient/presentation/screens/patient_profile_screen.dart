import 'package:flutter/material.dart';

import '../../../auth/domain/entities/user_profile.dart';
import '../../../auth/presentation/auth_session_scope.dart';
import '../../../auth/presentation/models/auth_session_state.dart';
import '../../../auth/presentation/widgets/auth_account_menu.dart';

class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AuthSessionScope.of(context);
    final state = controller.state;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text('Profile'),
        actions: const [AuthAccountMenu(), SizedBox(width: 12)],
      ),
      body: switch (state) {
        AuthSessionRestoring() => const Center(
          child: CircularProgressIndicator(color: Color(0xFF117B6C)),
        ),
        AuthSessionProfileReady(:final profile) => _ProfileDetails(
          profile: profile,
        ),
        AuthSessionFailure(:final message) => _ProfileMessage(
          message: message,
          onRetry: controller.retryProfileLoad,
        ),
        AuthSessionProfileMissing() => _ProfileMessage(
          message: 'Profile information is not available for this account.',
          onRetry: controller.retryProfileLoad,
        ),
        AuthSessionSignedOut() => const _ProfileMessage(
          message: 'You are signed out. Sign in to view your profile.',
        ),
      },
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final role = switch (profile.role) {
      UserRole.patient => 'Patient',
      UserRole.clinicOwner => 'Clinic owner',
    };

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: const Color(0xFFE0EFEB),
              child: Text(
                _initials(profile.name),
                style: const TextStyle(
                  color: Color(0xFF126E61),
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              profile.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF183B35),
                fontSize: 21,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 22),
            _ProfileInfoCard(
              rows: [
                _ProfileRow('Name', profile.name),
                _ProfileRow('Email', _optionalValue(profile.email)),
                _ProfileRow('Phone number', _optionalValue(profile.phone)),
                _ProfileRow('Account type', role),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty);
    final initials = words.take(2).map((word) => word[0].toUpperCase()).join();
    return initials.isEmpty ? '?' : initials;
  }

  static String _optionalValue(String? value) =>
      value == null || value.trim().isEmpty ? 'Not provided' : value;
}

class _ProfileInfoCard extends StatelessWidget {
  const _ProfileInfoCard({required this.rows});

  final List<_ProfileRow> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: Column(
        children: [
          for (var index = 0; index < rows.length; index++) ...[
            if (index > 0)
              const Divider(height: 1, color: Color(0xFFE9EFEC)),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 118,
                    child: Text(
                      rows[index].label,
                      style: const TextStyle(
                        color: Color(0xFF7C8D89),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rows[index].value,
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        color: Color(0xFF25463F),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProfileMessage extends StatelessWidget {
  const _ProfileMessage({required this.message, this.onRetry});

  final String message;
  final Future<void> Function()? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF52625D), height: 1.5),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileRow {
  const _ProfileRow(this.label, this.value);

  final String label;
  final String value;
}
