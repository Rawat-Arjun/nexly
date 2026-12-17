import 'package:flutter/material.dart';

import '../../data/datasources/mock_staff_queue_data.dart';
import '../../domain/entities/queue_patient.dart';
import '../../domain/services/demo_queue_manager.dart';
import '../../../auth/presentation/widgets/auth_account_menu.dart';
import '../widgets/queue_patient_tile.dart';

class ClinicStaffDashboardScreen extends StatefulWidget {
  const ClinicStaffDashboardScreen({super.key});

  @override
  State<ClinicStaffDashboardScreen> createState() =>
      _ClinicStaffDashboardScreenState();
}

class _ClinicStaffDashboardScreenState
    extends State<ClinicStaffDashboardScreen> {
  late final DemoQueueManager _queueManager;

  @override
  void initState() {
    super.initState();
    _queueManager = DemoQueueManager(entries: mockStaffQueue);
  }

  void _showFeedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _callNext() {
    final result = _queueManager.callNext();
    if (result == QueueActionResult.success) {
      setState(() {});
      _showFeedback(
        '${_queueManager.currentlyServing?.tokenNumber} is now being served.',
      );
      return;
    }

    final message = switch (result) {
      QueueActionResult.queuePaused => 'Resume the queue before calling next.',
      QueueActionResult.patientAlreadyServing =>
        'Mark the current patient as served or no-show first.',
      QueueActionResult.noWaitingPatients => 'There are no waiting patients.',
      _ => 'Unable to call the next patient.',
    };
    _showFeedback(message);
  }

  void _markCurrentAsServed() {
    final currentPatient = _queueManager.currentlyServing;
    if (currentPatient == null || !_queueManager.markCurrentAsServed()) {
      _showFeedback('There is no patient currently being served.');
      return;
    }

    setState(() {});
    _showFeedback('${currentPatient.tokenNumber} marked as served.');
  }

  void _markCurrentAsNoShow() {
    final currentPatient = _queueManager.currentlyServing;
    if (currentPatient == null || !_queueManager.markCurrentAsNoShow()) {
      _showFeedback('There is no patient currently being served.');
      return;
    }

    setState(() {});
    _showFeedback('${currentPatient.tokenNumber} marked as no-show.');
  }

  void _toggleQueuePause() {
    setState(() {
      if (_queueManager.isPaused) {
        _queueManager.resumeQueue();
      } else {
        _queueManager.pauseQueue();
      }
    });
    _showFeedback(_queueManager.isPaused ? 'Queue paused.' : 'Queue resumed.');
  }

  Future<void> _handlePatientAction(
    QueuePatient patient,
    QueuePatientAction action,
  ) async {
    switch (action) {
      case QueuePatientAction.giveEmergencyPriority:
        final confirmed = await _confirmAction(
          title: 'Give emergency priority?',
          message:
              'Move ${patient.patientName} (${patient.tokenNumber}) ahead of '
              'regular waiting patients?',
          confirmLabel: 'Give priority',
        );
        if (confirmed != true || !mounted) {
          return;
        }

        final result = _queueManager.giveEmergencyPriority(patient.tokenNumber);
        if (result == QueueActionResult.success) {
          setState(() {});
          _showFeedback(
            '${patient.tokenNumber} moved ahead of regular waiting patients.',
          );
        } else {
          _showFeedback('This patient is no longer waiting.');
        }

      case QueuePatientAction.cancelToken:
        final confirmed = await _confirmAction(
          title: 'Cancel patient token?',
          message:
              'Cancel ${patient.patientName}\'s token ${patient.tokenNumber}? '
              'This only updates the demo queue.',
          confirmLabel: 'Cancel token',
          isDestructive: true,
        );
        if (confirmed != true || !mounted) {
          return;
        }

        if (_queueManager.cancelPatientToken(patient.tokenNumber)) {
          setState(() {});
          _showFeedback('${patient.tokenNumber} cancelled.');
        } else {
          _showFeedback('This patient is no longer waiting.');
        }
    }
  }

  Future<bool?> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep as is'),
          ),
          FilledButton(
            style: isDestructive
                ? FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF9B4949),
                    foregroundColor: Colors.white,
                  )
                : null,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPatient = _queueManager.currentlyServing;
    final canCallNext =
        !_queueManager.isPaused &&
        currentPatient == null &&
        _queueManager.waitingPatientCount > 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        actions: const [AuthAccountMenu(), SizedBox(width: 12)],
        title: const Text(
          'Clinic Staff Dashboard',
          style: TextStyle(
            color: Color(0xFF183B35),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF4F0),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.developer_mode_rounded,
                          color: Color(0xFF197B6D),
                          size: 19,
                        ),
                        SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            'Development dashboard · demo queue data only',
                            style: TextStyle(
                              color: Color(0xFF35635A),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Today at a glance',
                              style: TextStyle(
                                color: Color(0xFF183B35),
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Manage your clinic queue',
                              style: TextStyle(
                                color: Color(0xFF7C8D89),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _toggleQueuePause,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF176F62),
                          side: const BorderSide(color: Color(0xFFD8E5E0)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          _queueManager.isPaused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                          size: 18,
                        ),
                        label: Text(
                          _queueManager.isPaused ? 'Resume' : 'Pause queue',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildOverviewCards(),
                  if (_queueManager.isPaused) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF1E3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.pause_circle_outline_rounded,
                            color: Color(0xFF94682C),
                            size: 19,
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Queue is paused. Call Next is disabled.',
                              style: TextStyle(
                                color: Color(0xFF785923),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  _buildCurrentPatientCard(currentPatient),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: canCallNext ? _callNext : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF117B6C),
                        disabledBackgroundColor: const Color(0xFFD4DEDA),
                        disabledForegroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      icon: const Icon(Icons.campaign_outlined, size: 19),
                      label: const Text('Call Next'),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Today\'s queue',
                          style: TextStyle(
                            color: Color(0xFF183B35),
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      Text(
                        '${_queueManager.entries.length} patients',
                        style: const TextStyle(
                          color: Color(0xFF648079),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_queueManager.entries.isEmpty)
                    _buildEmptyQueueState()
                  else
                    ..._queueManager.entries.map(
                      (patient) => Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: QueuePatientTile(
                          patient: patient,
                          onAction: (action) =>
                              _handlePatientAction(patient, action),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewCards() {
    final metrics = [
      (
        'Total today',
        _queueManager.totalPatientsToday,
        Icons.groups_2_outlined,
        const Color(0xFF1E7187),
      ),
      (
        'Waiting',
        _queueManager.waitingPatientCount,
        Icons.hourglass_bottom_rounded,
        const Color(0xFFB17B32),
      ),
      (
        'Completed',
        _queueManager.completedPatientCount,
        Icons.task_alt_rounded,
        const Color(0xFF16836F),
      ),
      (
        'Currently serving',
        _queueManager.currentlyServing == null ? '—' : '1',
        Icons.record_voice_over_outlined,
        const Color(0xFF6D63A4),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final columns = constraints.maxWidth >= 620 ? 4 : 2;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: metrics
              .map(
                (metric) => SizedBox(
                  width: cardWidth,
                  child: _OverviewMetricCard(
                    label: metric.$1,
                    value: metric.$2,
                    icon: metric.$3,
                    color: metric.$4,
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildCurrentPatientCard(QueuePatient? patient) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Currently serving',
            style: TextStyle(
              color: Color(0xFF183B35),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 11),
          if (patient == null)
            const Text(
              'No patient is being served right now.',
              style: TextStyle(color: Color(0xFF7C8D89), fontSize: 13),
            )
          else ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F2F8),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    patient.tokenNumber,
                    style: const TextStyle(
                      color: Color(0xFF176D9A),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    patient.patientName,
                    style: const TextStyle(
                      color: Color(0xFF25463F),
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 9,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _markCurrentAsServed,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF176F62),
                    side: const BorderSide(color: Color(0xFFD8E5E0)),
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 17),
                  label: const Text('Mark as Served'),
                ),
                OutlinedButton.icon(
                  onPressed: _markCurrentAsNoShow,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF94682C),
                    side: const BorderSide(color: Color(0xFFE9DCC6)),
                  ),
                  icon: const Icon(Icons.person_off_outlined, size: 17),
                  label: const Text('Mark as No-show'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyQueueState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: const Text(
        'There are no patients in today\'s demo queue.',
        textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF7C8D89), fontSize: 13),
      ),
    );
  }
}

class _OverviewMetricCard extends StatelessWidget {
  const _OverviewMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final Object value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: const TextStyle(
              color: Color(0xFF183B35),
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF7C8D89),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
