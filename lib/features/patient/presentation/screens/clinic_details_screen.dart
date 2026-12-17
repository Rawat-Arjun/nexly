import 'package:flutter/material.dart';

import '../../../auth/domain/errors/api_failure.dart';
import '../../../auth/domain/errors/auth_failure.dart';
import '../../domain/entities/patient_active_queue.dart';
import '../../domain/entities/patient_clinic.dart';
import '../../domain/entities/patient_queue_status.dart';
import '../../domain/repositories/patient_clinic_repository.dart';

class ClinicDetailsScreen extends StatefulWidget {
  const ClinicDetailsScreen({
    required this.clinic,
    required this.repository,
    this.onQueueJoined,
    super.key,
  });

  final PatientClinic clinic;
  final PatientClinicRepository repository;
  final VoidCallback? onQueueJoined;

  @override
  State<ClinicDetailsScreen> createState() => _ClinicDetailsScreenState();
}

class _ClinicDetailsScreenState extends State<ClinicDetailsScreen> {
  Map<String, PatientQueueStatus?> _queueStatuses = const {};
  String? _errorMessage;
  String? _joiningDoctorId;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQueueStatuses();
  }

  Future<void> _loadQueueStatuses() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _queueStatuses = const {};
    });
    try {
      final statuses = await Future.wait(
        widget.clinic.doctors.map((doctor) async {
          final status = await widget.repository.getQueueStatus(
            widget.clinic,
            doctor,
          );
          return MapEntry(doctor.id, status);
        }),
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _queueStatuses = Map.fromEntries(statuses);
        _isLoading = false;
      });
    } on ApiFailure catch (failure) {
      if (mounted) {
        setState(() {
          _errorMessage = failure.message;
          _isLoading = false;
        });
      }
    } on AuthFailure catch (failure) {
      if (mounted) {
        setState(() {
          _errorMessage = failure.message;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _confirmJoinQueue(
    PatientDoctor doctor,
    PatientQueueStatus status,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Join this queue?'),
        content: Text(
          'Join ${widget.clinic.name} with ${doctor.name}?'
          '${status.estimatedWaitMinutes == null ? '' : ' Current estimated wait: '
              '${status.estimatedWaitMinutes!.round()} minutes.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Confirm & Join'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _joiningDoctorId = doctor.id);
    try {
      final token = await widget.repository.joinQueue(widget.clinic, doctor);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text('Token $token added to queue.')));
      Navigator.of(context).pop();
      widget.onQueueJoined?.call();
    } on ApiFailure catch (failure) {
      _showJoinError(failure.message);
    } on AuthFailure catch (failure) {
      _showJoinError(failure.message);
    }
  }

  void _showJoinError(String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _joiningDoctorId = null;
      _errorMessage = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    final clinic = widget.clinic;
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text('Clinic details'),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF117B6C),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clinic.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        clinic.city,
                        style: const TextStyle(color: Color(0xFFD8EEE8)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Average consultation time: '
                        '${clinic.averageConsultationTime.round()} minutes',
                        style: const TextStyle(
                          color: Color(0xFFE5F3EF),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Doctors and queue status',
                  style: TextStyle(
                    color: Color(0xFF183B35),
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (_errorMessage case final message?) ...[
                  const SizedBox(height: 12),
                  _QueueStatusError(
                    message: message,
                    onRetry: _loadQueueStatuses,
                  ),
                ],
                const SizedBox(height: 12),
                if (clinic.doctors.isEmpty)
                  const _ClinicDetailMessage(
                    icon: Icons.medical_services_outlined,
                    message: 'No doctors are currently listed for this clinic.',
                  )
                else if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 30),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF117B6C),
                      ),
                    ),
                  )
                else
                  ...clinic.doctors.map(
                    (doctor) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _DoctorQueueCard(
                        doctor: doctor,
                        status: _queueStatuses[doctor.id],
                        isJoining: _joiningDoctorId == doctor.id,
                        onJoin: _queueStatuses[doctor.id]?.status ==
                                PatientQueueSessionStatus.active
                            ? () => _confirmJoinQueue(
                                doctor,
                                _queueStatuses[doctor.id]!,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DoctorQueueCard extends StatelessWidget {
  const _DoctorQueueCard({
    required this.doctor,
    required this.status,
    required this.isJoining,
    required this.onJoin,
  });

  final PatientDoctor doctor;
  final PatientQueueStatus? status;
  final bool isJoining;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final statusLabel = switch (status?.status) {
      PatientQueueSessionStatus.active => 'Active',
      PatientQueueSessionStatus.paused => 'Paused',
      PatientQueueSessionStatus.completed => 'Completed',
      null => 'No queue session today',
    };
    final statusColor = status?.status == PatientQueueSessionStatus.active
        ? const Color(0xFF16836F)
        : const Color(0xFF7C8D89);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            doctor.name,
            style: const TextStyle(
              color: Color(0xFF183B35),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            doctor.specialization,
            style: const TextStyle(color: Color(0xFF687C77), fontSize: 13),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Average consultation: '
                  '${doctor.averageConsultationTime.round()} min',
                  style: const TextStyle(
                    color: Color(0xFF687C77),
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                statusLabel,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if (status != null) ...[
            const Divider(height: 24),
            _QueueStatusDetails(status: status!),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: isJoining ? null : onJoin,
            child: isJoining
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Join Queue'),
          ),
        ],
      ),
    );
  }
}

class _QueueStatusDetails extends StatelessWidget {
  const _QueueStatusDetails({required this.status});

  final PatientQueueStatus status;

  @override
  Widget build(BuildContext context) {
    final wait = status.estimatedWaitMinutes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${status.patientsWaiting} patients waiting'),
        const SizedBox(height: 4),
        Text(
          wait == null
              ? 'Estimated wait unavailable'
              : wait == 0
              ? 'No wait currently estimated'
              : 'Estimated wait: ${wait.round()} minutes',
          style: const TextStyle(color: Color(0xFF687C77), fontSize: 12),
        ),
        if (status.currentServingToken case final token?) ...[
          const SizedBox(height: 4),
          Text('Currently serving: $token'),
        ],
        if (status.nextWaitingToken case final token?) ...[
          const SizedBox(height: 4),
          Text('Next waiting: $token'),
        ],
      ],
    );
  }
}

class _ClinicDetailMessage extends StatelessWidget {
  const _ClinicDetailMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 18),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF8A9995), size: 38),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF687C77), height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _QueueStatusError extends StatelessWidget {
  const _QueueStatusError({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            message,
            style: const TextStyle(color: Color(0xFF8E3F3A), height: 1.4),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}
