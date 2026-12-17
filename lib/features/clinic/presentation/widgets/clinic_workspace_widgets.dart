import 'package:flutter/material.dart';

import '../../../auth/domain/errors/api_failure.dart';
import '../../../auth/domain/errors/auth_failure.dart';
import '../../../auth/presentation/widgets/auth_account_menu.dart';
import '../../domain/entities/clinic_owner_clinic.dart';

abstract final class ClinicColors {
  static const canvas = Color(0xFFF2F7F5);
  static const ink = Color(0xFF163B34);
  static const muted = Color(0xFF637A74);
  static const primary = Color(0xFF117B6C);
  static const deep = Color(0xFF0D5E53);
  static const mint = Color(0xFFE5F3EF);
  static const line = Color(0xFFDCE9E4);
  static const amber = Color(0xFF9A5A13);
  static const amberTint = Color(0xFFFFF5E5);
  static const error = Color(0xFF9C423A);
}

class ClinicWorkspaceScaffold extends StatelessWidget {
  const ClinicWorkspaceScaffold({
    required this.children,
    this.onRefresh,
    super.key,
  });

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClinicColors.canvas,
      appBar: AppBar(
        backgroundColor: ClinicColors.canvas,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 20,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: ClinicColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.medical_services_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'NEXLY',
                  style: TextStyle(
                    color: ClinicColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                Text(
                  'Clinic workspace',
                  style: TextStyle(
                    color: ClinicColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: const [AuthAccountMenu(), SizedBox(width: 12)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: RefreshIndicator.adaptive(
            onRefresh: onRefresh ?? () async {},
            notificationPredicate: (notification) =>
                onRefresh != null && notification.depth == 0,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class ClinicPageHeader extends StatelessWidget {
  const ClinicPageHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.icon,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ClinicColors.deep, ClinicColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24115E53),
            blurRadius: 22,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Colors.white, size: 25),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  eyebrow.toUpperCase(),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.76),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ClinicSectionHeading extends StatelessWidget {
  const ClinicSectionHeading({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ClinicColors.ink,
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: const TextStyle(
              color: ClinicColors.muted,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }
}

class ClinicSelectionCard extends StatelessWidget {
  const ClinicSelectionCard({
    required this.clinics,
    required this.selectedClinic,
    required this.onSelected,
    super.key,
  });

  final List<ClinicOwnerClinic> clinics;
  final ClinicOwnerClinic selectedClinic;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final statusColor = selectedClinic.isActive
        ? ClinicColors.primary
        : ClinicColors.amber;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: ClinicColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: ClinicColors.mint,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.local_hospital_outlined,
              color: ClinicColors.primary,
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: clinics.length > 1
                ? DropdownButtonFormField<String>(
                    initialValue: selectedClinic.id,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Your clinic',
                      isDense: true,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    items: [
                      for (final clinic in clinics)
                        DropdownMenuItem(
                          value: clinic.id,
                          child: Text(
                            clinic.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) {
                      if (id != null) onSelected(id);
                    },
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        selectedClinic.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ClinicColors.ink,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        selectedClinic.city,
                        style: const TextStyle(
                          color: ClinicColors.muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: selectedClinic.isActive
                  ? ClinicColors.mint
                  : ClinicColors.amberTint,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              selectedClinic.isActive ? 'ACTIVE' : 'INACTIVE',
              style: TextStyle(
                color: statusColor,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ClinicErrorCard extends StatelessWidget {
  const ClinicErrorCard({
    required this.message,
    required this.onRetry,
    super.key,
  });

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEFED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFF9C423A),
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF803B35),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 5),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 17),
                    label: const Text('Retry'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ClinicLoadingSkeleton extends StatelessWidget {
  const ClinicLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading clinic information',
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ClinicColors.line),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SkeletonBar(width: 132, height: 16),
            SizedBox(height: 17),
            Row(
              children: [
                Expanded(child: _SkeletonBar(height: 66)),
                SizedBox(width: 10),
                Expanded(child: _SkeletonBar(height: 66)),
              ],
            ),
            SizedBox(height: 12),
            _SkeletonBar(height: 42),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1EE),
        borderRadius: BorderRadius.circular(11),
      ),
    );
  }
}

class ClinicDetailsForm extends StatefulWidget {
  const ClinicDetailsForm({
    required this.clinic,
    required this.onSubmit,
    super.key,
  });

  final ClinicOwnerClinic? clinic;
  final Future<void> Function({
    required String name,
    required String city,
    required num averageConsultationTime,
  })
  onSubmit;

  @override
  State<ClinicDetailsForm> createState() => _ClinicDetailsFormState();
}

class _ClinicDetailsFormState extends State<ClinicDetailsForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _cityController;
  late final TextEditingController _consultationController;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.clinic?.name ?? '');
    _cityController = TextEditingController(text: widget.clinic?.city ?? '');
    _consultationController = TextEditingController(
      text: widget.clinic?.averageConsultationTime.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(ClinicDetailsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clinic?.id != widget.clinic?.id ||
        oldWidget.clinic?.name != widget.clinic?.name ||
        oldWidget.clinic?.city != widget.clinic?.city ||
        oldWidget.clinic?.averageConsultationTime !=
            widget.clinic?.averageConsultationTime) {
      _nameController.text = widget.clinic?.name ?? '';
      _cityController.text = widget.clinic?.city ?? '';
      _consultationController.text =
          widget.clinic?.averageConsultationTime.toString() ?? '';
      _errorMessage = null;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _consultationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCreating = widget.clinic == null;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: ClinicColors.line),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isCreating ? 'Register your clinic' : 'Clinic details',
              style: const TextStyle(
                color: ClinicColors.ink,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'These are the clinic fields currently supported by the backend.',
              style: TextStyle(
                color: ClinicColors.muted,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Clinic name',
                prefixIcon: Icon(Icons.local_hospital_outlined),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _cityController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'City',
                prefixIcon: Icon(Icons.location_city_outlined),
              ),
              validator: _requiredValidator,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _consultationController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Average consultation time (minutes)',
                prefixIcon: Icon(Icons.schedule_rounded),
              ),
              validator: _positiveNumberValidator,
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(
                  color: Color(0xFF9C423A),
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 13),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSaving ? null : _submit,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        isCreating
                            ? Icons.add_business_outlined
                            : Icons.save_outlined,
                      ),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : isCreating
                      ? 'Register clinic'
                      : 'Save clinic details',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final isCreating = widget.clinic == null;
    final consultationTime = double.parse(_consultationController.text.trim());

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });
    try {
      await widget.onSubmit(
        name: _nameController.text.trim(),
        city: _cityController.text.trim(),
        averageConsultationTime: consultationTime,
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                isCreating ? 'Clinic registered.' : 'Clinic details saved.',
              ),
            ),
          );
      }
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _errorMessage = failure.message);
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _errorMessage = failure.message);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  static String? _requiredValidator(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  static String? _positiveNumberValidator(String? value) {
    final number = double.tryParse(value?.trim() ?? '');
    if (number == null || !number.isFinite || number < 1) {
      return 'Enter a number of at least 1 minute.';
    }
    return null;
  }
}

class ClinicUnavailableCard extends StatelessWidget {
  const ClinicUnavailableCard({
    required this.heading,
    required this.message,
    required this.nextStep,
    this.icon = Icons.link_off_rounded,
    super.key,
  });

  final String heading;
  final String message;
  final String nextStep;
  final IconData icon;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: ClinicColors.amberTint,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: ClinicColors.amber, size: 23),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: ClinicColors.amberTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'NOT CONNECTED',
                        style: TextStyle(
                          color: ClinicColors.amber,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.75,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      heading,
                      style: const TextStyle(
                        color: ClinicColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            message,
            style: const TextStyle(
              color: ClinicColors.muted,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ClinicColors.canvas,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: ClinicColors.primary,
                  size: 17,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    nextStep,
                    style: const TextStyle(
                      color: ClinicColors.ink,
                      fontSize: 12,
                      height: 1.45,
                      fontWeight: FontWeight.w600,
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
}

class ClinicEmptyStateCard extends StatelessWidget {
  const ClinicEmptyStateCard({
    required this.icon,
    required this.title,
    required this.message,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 23),
      decoration: BoxDecoration(
        color: ClinicColors.mint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: ClinicColors.primary, size: 27),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ClinicColors.ink,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: ClinicColors.muted,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class ClinicInfoRow extends StatelessWidget {
  const ClinicInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: ClinicColors.mint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: ClinicColors.primary, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: ClinicColors.muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: ClinicColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
