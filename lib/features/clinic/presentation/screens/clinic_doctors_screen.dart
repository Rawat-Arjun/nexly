import 'dart:async';

import 'package:flutter/material.dart';

import '../../../auth/domain/errors/api_failure.dart';
import '../../../auth/domain/errors/auth_failure.dart';
import '../../domain/entities/clinic_owner_clinic.dart';
import '../clinic_workspace_controller.dart';
import '../widgets/clinic_workspace_widgets.dart';

class ClinicDoctorsScreen extends StatefulWidget {
  const ClinicDoctorsScreen({
    required this.workspace,
    required this.clinic,
    required this.onOpenDashboard,
    super.key,
  });

  final ClinicWorkspaceController workspace;
  final ClinicOwnerClinic? clinic;
  final VoidCallback onOpenDashboard;

  @override
  State<ClinicDoctorsScreen> createState() => _ClinicDoctorsScreenState();
}

class _ClinicDoctorsScreenState extends State<ClinicDoctorsScreen> {
  List<ClinicDoctor> _doctors = const [];
  Map<String, ClinicQueueBoard> _boards = const {};
  String? _error;
  String? _busyDoctorId;
  bool _isLoading = false;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(ClinicDoctorsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clinic?.id != widget.clinic?.id ||
        oldWidget.clinic?.isActive != widget.clinic?.isActive) {
      unawaited(_load());
    }
  }

  Future<void> _load() async {
    final generation = ++_loadGeneration;
    final clinic = widget.clinic;
    if (clinic == null || !clinic.isActive) {
      setState(() {
        _doctors = const [];
        _boards = const {};
        _error = null;
        _isLoading = false;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final doctors = await widget.workspace.repository.getDoctors(clinic.id);
      final loadedBoards = await Future.wait(
        doctors.map(
          (doctor) => widget.workspace.repository.getQueueBoard(
            clinicId: clinic.id,
            doctor: doctor,
          ),
        ),
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _doctors = doctors;
        _boards = {
          for (var index = 0; index < doctors.length; index++)
            doctors[index].id: loadedBoards[index],
        };
        _isLoading = false;
      });
    } on ApiFailure catch (failure) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = failure.message;
        _isLoading = false;
      });
    } on AuthFailure catch (failure) {
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _error = failure.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _showDoctorForm({ClinicDoctor? doctor}) async {
    final clinic = widget.clinic;
    if (clinic == null || !clinic.isActive) return;
    final details = await showDialog<_DoctorDetails>(
      context: context,
      builder: (context) => _DoctorEditorDialog(doctor: doctor),
    );
    if (details == null || !mounted) return;

    setState(() => _busyDoctorId = doctor?.id ?? 'new');
    try {
      if (doctor == null) {
        await widget.workspace.repository.createDoctor(
          clinicId: clinic.id,
          name: details.name,
          specialization: details.specialization,
          averageConsultationTime: details.averageConsultationTime,
        );
      } else {
        await widget.workspace.repository.updateDoctor(
          clinicId: clinic.id,
          doctor: doctor,
          name: details.name,
          specialization: details.specialization,
          averageConsultationTime: details.averageConsultationTime,
        );
      }
      if (!mounted) return;
      _showMessage(
        doctor == null ? 'Doctor added.' : 'Doctor details updated.',
      );
      await _load();
    } on ApiFailure catch (failure) {
      if (mounted) _showMessage(failure.message, isError: true);
    } on AuthFailure catch (failure) {
      if (mounted) _showMessage(failure.message, isError: true);
    } finally {
      if (mounted) setState(() => _busyDoctorId = null);
    }
  }

  Future<void> _setAvailability(ClinicDoctor doctor, bool isActive) async {
    final clinic = widget.clinic;
    if (clinic == null || !clinic.isActive) return;
    if (!isActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Deactivate doctor?'),
          content: Text(
            '${doctor.name} will no longer be available for new queue entries.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Deactivate'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    setState(() => _busyDoctorId = doctor.id);
    try {
      await widget.workspace.repository.setDoctorAvailability(
        clinicId: clinic.id,
        doctor: doctor,
        isActive: isActive,
      );
      if (!mounted) return;
      _showMessage(
        isActive
            ? '${doctor.name} is available for patients.'
            : '${doctor.name} is unavailable to new patients.',
      );
      await _load();
    } on ApiFailure catch (failure) {
      if (mounted) _showMessage(failure.message, isError: true);
    } on AuthFailure catch (failure) {
      if (mounted) _showMessage(failure.message, isError: true);
    } finally {
      if (mounted) setState(() => _busyDoctorId = null);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? ClinicColors.error : ClinicColors.deep,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final clinic = widget.clinic;
    return ClinicWorkspaceScaffold(
      onRefresh: _load,
      children: [
        ClinicPageHeader(
          eyebrow: clinic?.name ?? 'Clinic workspace',
          title: 'Doctors',
          subtitle:
              'Manage your medical team, availability, and current sessions.',
          icon: Icons.medical_services_outlined,
        ),
        const SizedBox(height: 17),
        if (widget.workspace.isLoading)
          const ClinicLoadingSkeleton()
        else if (clinic == null)
          ClinicUnavailableCard(
            heading: 'Register your clinic first',
            message:
                'Doctors can only be managed after a clinic is associated '
                'with your authenticated account.',
            nextStep: 'Open Dashboard to register your clinic.',
            icon: Icons.domain_disabled_outlined,
          )
        else if (!clinic.isActive)
          const ClinicUnavailableCard(
            heading: 'Doctor management is unavailable',
            message:
                'This clinic is inactive, so its doctors cannot be managed '
                'or accept new patients.',
            nextStep:
                'Clinic reactivation is not supported by the current backend. '
                'Contact an administrator.',
            icon: Icons.pause_circle_outline_rounded,
          )
        else if (widget.workspace.errorMessage case final message?)
          ClinicErrorCard(
            message: message,
            onRetry: widget.workspace.refreshClinics,
          )
        else ...[
          ClinicSelectionCard(
            clinics: widget.workspace.clinics,
            selectedClinic: clinic,
            onSelected: widget.workspace.selectClinic,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: ClinicSectionHeading(
                  title: 'Your doctors',
                  subtitle: 'Availability and queue session status',
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: _busyDoctorId == 'new'
                    ? null
                    : () => _showDoctorForm(),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                label: const Text('Add'),
              ),
            ],
          ),
          const SizedBox(height: 11),
          if (_isLoading)
            const ClinicLoadingSkeleton()
          else if (_error case final message?)
            ClinicErrorCard(message: message, onRetry: _load)
          else if (_doctors.isEmpty)
            const ClinicEmptyStateCard(
              icon: Icons.medical_services_outlined,
              title: 'No doctors have been added',
              message:
                  'Add your clinic’s doctors to make them available for '
                  'patient discovery and queue sessions.',
            )
          else
            ..._doctors.map(
              (doctor) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _DoctorCard(
                  doctor: doctor,
                  board: _boards[doctor.id],
                  isBusy: _busyDoctorId == doctor.id,
                  onEdit: () => _showDoctorForm(doctor: doctor),
                  onAvailabilityChanged: (value) =>
                      _setAvailability(doctor, value),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.doctor,
    required this.board,
    required this.isBusy,
    required this.onEdit,
    required this.onAvailabilityChanged,
  });

  final ClinicDoctor doctor;
  final ClinicQueueBoard? board;
  final bool isBusy;
  final VoidCallback onEdit;
  final ValueChanged<bool> onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    final statusColor = doctor.isActive
        ? ClinicColors.primary
        : ClinicColors.muted;
    final sessionLabel = switch (board?.sessionStatus) {
      ClinicQueueSessionStatus.active => 'Queue active',
      ClinicQueueSessionStatus.paused => 'Queue paused',
      ClinicQueueSessionStatus.completed => 'Queue completed',
      null => 'No queue session today',
    };
    final serving = board?.currentlyServing?.displayToken;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ClinicColors.line),
        boxShadow: const [
          BoxShadow(
            color: Color(0x07163B34),
            blurRadius: 13,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: doctor.isActive
                    ? ClinicColors.mint
                    : const Color(0xFFF0F2F1),
                child: Icon(Icons.person_outline_rounded, color: statusColor),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ClinicColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      doctor.specialization,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ClinicColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit doctor',
                onPressed: isBusy ? null : onEdit,
                icon: const Icon(Icons.edit_outlined),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: [
              _InfoPill(
                icon: Icons.schedule_rounded,
                text: '${doctor.averageConsultationTime} min consultation',
              ),
              _InfoPill(
                icon: doctor.isActive
                    ? Icons.check_circle_outline_rounded
                    : Icons.block_outlined,
                text: doctor.isActive ? 'Available' : 'Not accepting patients',
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 13),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ClinicColors.canvas,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.confirmation_number_outlined,
                      color: ClinicColors.primary,
                      size: 17,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        sessionLabel,
                        style: const TextStyle(
                          color: ClinicColors.ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (board?.sessionId != null)
                      Text(
                        '${board!.patientsWaiting} waiting',
                        style: const TextStyle(
                          color: ClinicColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
                if (board?.sessionId != null) ...[
                  const SizedBox(height: 7),
                  Text(
                    serving == null
                        ? 'No patient is currently being served.'
                        : 'Currently serving $serving',
                    style: const TextStyle(
                      color: ClinicColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctor.isActive
                          ? 'Doctor is available'
                          : 'Doctor is unavailable',
                      style: const TextStyle(
                        color: ClinicColors.ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Controls whether patients can join this doctor’s queue',
                      style: TextStyle(color: ClinicColors.muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: doctor.isActive,
                onChanged: isBusy ? null : onAvailabilityChanged,
              ),
            ],
          ),
          if (isBusy) const LinearProgressIndicator(minHeight: 2),
        ],
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.text,
    this.color = ClinicColors.muted,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: ClinicColors.canvas,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 5),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorDetails {
  const _DoctorDetails({
    required this.name,
    required this.specialization,
    required this.averageConsultationTime,
  });

  final String name;
  final String specialization;
  final num averageConsultationTime;
}

class _DoctorEditorDialog extends StatefulWidget {
  const _DoctorEditorDialog({required this.doctor});

  final ClinicDoctor? doctor;

  @override
  State<_DoctorEditorDialog> createState() => _DoctorEditorDialogState();
}

class _DoctorEditorDialogState extends State<_DoctorEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _specializationController;
  late final TextEditingController _consultationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.doctor?.name ?? '');
    _specializationController = TextEditingController(
      text: widget.doctor?.specialization ?? '',
    );
    _consultationController = TextEditingController(
      text: widget.doctor?.averageConsultationTime.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specializationController.dispose();
    _consultationController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final consultationTime = num.tryParse(_consultationController.text.trim());
    if (consultationTime == null) return;
    Navigator.pop(
      context,
      _DoctorDetails(
        name: _nameController.text.trim(),
        specialization: _specializationController.text.trim(),
        averageConsultationTime: consultationTime,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.doctor != null;
    return AlertDialog(
      title: Text(isEditing ? 'Edit doctor' : 'Add doctor'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Doctor name'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a doctor name.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _specializationController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Specialization'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a specialization.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _consultationController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Consultation time (minutes)',
                ),
                validator: (value) {
                  final minutes = num.tryParse(value?.trim() ?? '');
                  if (minutes == null || minutes <= 0) {
                    return 'Enter a time greater than zero.';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(isEditing ? 'Save changes' : 'Add doctor'),
        ),
      ],
    );
  }
}
