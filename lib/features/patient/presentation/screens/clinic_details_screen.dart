import 'package:flutter/material.dart';

import '../../data/datasources/mock_queue_data_source.dart';
import '../../domain/entities/clinic.dart';
import '../../domain/entities/queue_ticket.dart';
import 'clinic_queue_list_screen.dart';
import 'patient_queue_status_screen.dart';

class ClinicDetailsScreen extends StatefulWidget {
  const ClinicDetailsScreen({
    required this.clinic,
    required this.queueDataSource,
    super.key,
  });

  final Clinic clinic;
  final MockQueueDataSource queueDataSource;

  @override
  State<ClinicDetailsScreen> createState() => _ClinicDetailsScreenState();
}

class _ClinicDetailsScreenState extends State<ClinicDetailsScreen> {
  Clinic get clinic => widget.clinic;

  Future<void> _confirmAndJoinQueue() async {
    final estimatedWaitMinutes = widget.queueDataSource
        .estimatedWaitMinutesForQueue(clinic);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Join this clinic\'s queue?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Review this demo queue entry before continuing:',
              style: TextStyle(color: Color(0xFF687C77), height: 1.4),
            ),
            const SizedBox(height: 14),
            Text(
              clinic.name,
              style: const TextStyle(
                color: Color(0xFF183B35),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              clinic.doctor,
              style: const TextStyle(color: Color(0xFF687C77), fontSize: 13),
            ),
            const SizedBox(height: 10),
            Text(
              estimatedWaitMinutes == null
                  ? 'Estimated wait is unavailable'
                  : estimatedWaitMinutes == 0
                  ? 'Estimated wait: no wait'
                  : 'Estimated wait: ~$estimatedWaitMinutes min',
              style: const TextStyle(
                color: Color(0xFF25463F),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Demo values only. This estimate is not live.',
              style: TextStyle(color: Color(0xFF83938E), fontSize: 12),
            ),
          ],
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

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Flexible(
              child: Text(
                'Preparing your demo token...',
                style: TextStyle(color: Color(0xFF25463F)),
              ),
            ),
          ],
        ),
      ),
    );

    final ticket = await widget.queueDataSource.joinQueue(clinic);
    if (!mounted) {
      return;
    }

    Navigator.of(context, rootNavigator: true).pop();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PatientQueueStatusScreen(
          ticket: ticket,
          queueDataSource: widget.queueDataSource,
        ),
      ),
    );
  }

  void _openQueueList() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ClinicQueueListScreen(
          clinic: clinic,
          queueDataSource: widget.queueDataSource,
        ),
      ),
    );
  }

  void _openQueueStatus(QueueTicket ticket) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PatientQueueStatusScreen(
          ticket: ticket,
          queueDataSource: widget.queueDataSource,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = clinic.isOpen
        ? const Color(0xFF117B6C)
        : const Color(0xFF52625D);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Clinic details',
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
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF117B6C),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x20173B35),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2D8D7D),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.medical_services_outlined,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const Spacer(),
                            _ClinicStatusBadge(
                              isOpen: clinic.isOpen,
                              color: statusColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          clinic.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2D8D7D),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            clinic.specialty,
                            style: const TextStyle(
                              color: Color(0xFFE5F3EF),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: Color(0xFF4A9788)),
                        ),
                        const Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              color: Color(0xFFD8EEE8),
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Consulting doctor',
                              style: TextStyle(
                                color: Color(0xFFD8EEE8),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Padding(
                          padding: const EdgeInsets.only(left: 30),
                          child: Text(
                            clinic.doctor,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ClinicAddressCard(clinic: clinic),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE8EEEB)),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x09183B35),
                          blurRadius: 15,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Current queue',
                                    style: TextStyle(
                                      color: Color(0xFF183B35),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Sample estimates · not live',
                                    style: TextStyle(
                                      color: Color(0xFF52625D),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE4F2ED),
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: const Icon(
                                Icons.groups_2_outlined,
                                color: Color(0xFF117B6C),
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        StreamBuilder<List<QueueTicket>>(
                          stream: widget.queueDataSource.watchQueue(clinic),
                          initialData: widget.queueDataSource.queueForClinic(
                            clinic,
                          ),
                          builder: (context, _) {
                            final waitingCount = widget.queueDataSource
                                .waitingCountFor(clinic);
                            final estimatedWaitMinutes = widget.queueDataSource
                                .estimatedWaitMinutesForQueue(clinic);
                            return Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _ClinicQueueMetric(
                                        icon: Icons.people_alt_outlined,
                                        label: 'PATIENTS WAITING',
                                        value: clinic.isOpen
                                            ? '$waitingCount'
                                            : '—',
                                        detail: clinic.isOpen
                                            ? 'in the clinic queue'
                                            : 'queue unavailable',
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: _ClinicQueueMetric(
                                        icon: Icons.schedule_rounded,
                                        label: 'ESTIMATED WAIT',
                                        value: estimatedWaitMinutes == null
                                            ? '—'
                                            : estimatedWaitMinutes == 0
                                            ? 'No wait'
                                            : '~$estimatedWaitMinutes min',
                                        detail: clinic.isOpen
                                            ? 'sample estimate'
                                            : 'check later',
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton.icon(
                                    onPressed: _openQueueList,
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF117B6C),
                                      side: const BorderSide(
                                        color: Color(0xFFD8E5E0),
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.format_list_bulleted_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      'View Queue · $waitingCount waiting',
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE9EFEC))),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    clinic.isOpen
                        ? 'Demo queue only · estimates are not live'
                        : 'Queue unavailable while this clinic is closed',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF7C8D89), fontSize: 12),
                  ),
                  const SizedBox(height: 9),
                  StreamBuilder<List<QueueTicket>>(
                    stream: widget.queueDataSource.watchQueue(clinic),
                    initialData: widget.queueDataSource.queueForClinic(clinic),
                    builder: (context, _) {
                      final activeTicket = widget.queueDataSource
                          .activeTicketForClinic(clinic);
                      return SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: !clinic.isOpen
                              ? null
                              : activeTicket == null
                              ? _confirmAndJoinQueue
                              : () => _openQueueStatus(activeTicket),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF117B6C),
                            disabledBackgroundColor: const Color(0xFFD4DEDA),
                            disabledForegroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: Text(
                            activeTicket == null
                                ? 'Join Queue'
                                : 'View My Queue',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ClinicAddressCard extends StatelessWidget {
  const _ClinicAddressCard({required this.clinic});

  final Clinic clinic;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EEEB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x09183B35),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF117B6C),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: Colors.white,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Clinic address',
                  style: TextStyle(
                    color: Color(0xFF52625D),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  clinic.address,
                  style: const TextStyle(
                    color: Color(0xFF25463F),
                    fontSize: 14,
                    height: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  clinic.distance,
                  style: const TextStyle(
                    color: Color(0xFF74847F),
                    fontSize: 12,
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

class _ClinicQueueMetric extends StatelessWidget {
  const _ClinicQueueMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F7F5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: const Color(0xFF117B6C)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF52625D),
                    fontSize: 9,
                    letterSpacing: 0.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF183B35),
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF52625D), fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _ClinicStatusBadge extends StatelessWidget {
  const _ClinicStatusBadge({required this.isOpen, required this.color});

  final bool isOpen;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: isOpen ? const Color(0xFFE8F5EF) : const Color(0xFFF0F2F1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            isOpen ? 'Open now' : 'Closed',
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
