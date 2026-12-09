import 'package:flutter/material.dart';

import '../../data/datasources/mock_queue_data_source.dart';
import '../../domain/entities/queue_ticket.dart';
import '../widgets/queue_info.dart';

class PatientQueueStatusScreen extends StatefulWidget {
  const PatientQueueStatusScreen({
    required this.ticket,
    required this.queueDataSource,
    super.key,
  });

  final QueueTicket ticket;
  final MockQueueDataSource queueDataSource;

  @override
  State<PatientQueueStatusScreen> createState() =>
      _PatientQueueStatusScreenState();
}

class _PatientQueueStatusScreenState extends State<PatientQueueStatusScreen> {
  Future<void> _confirmCancelQueue(QueueTicket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this queue?'),
        content: Text(
          'Demo token ${ticket.tokenNumber} will be removed from this clinic '
          'queue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep queue'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF9B4949),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cancel Queue'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final cancelledTicket = widget.queueDataSource.cancelQueue(ticket);
    if (cancelledTicket == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This queue entry is no longer active.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final clinic = widget.ticket.clinic;
    final queueDataSource = widget.queueDataSource;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'My queue',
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
            child: StreamBuilder<List<QueueTicket>>(
              stream: queueDataSource.watchQueue(clinic),
              initialData: queueDataSource.queueForClinic(clinic),
              builder: (context, snapshot) {
                final queue =
                    snapshot.data ?? queueDataSource.queueForClinic(clinic);
                final ticket =
                    queue.cast<QueueTicket?>().firstWhere(
                      (entry) =>
                          entry?.tokenNumber == widget.ticket.tokenNumber,
                      orElse: () => null,
                    ) ??
                    widget.ticket.copyWith(status: QueueStatus.cancelled);
                final position = queueDataSource.positionOf(ticket);
                final estimatedWaitMinutes = queueDataSource
                    .estimatedWaitMinutesFor(ticket);
                final waitingCount = queueDataSource.waitingCountFor(clinic);
                final currentlyServing = queueDataSource.currentlyServingFor(
                  clinic,
                );
                final nextInLine = queueDataSource.nextInLineFor(clinic);
                final isWaiting = ticket.status == QueueStatus.waiting;
                final isNextInLine = ticket.status == QueueStatus.nextInLine;
                final isServing = ticket.status == QueueStatus.serving;
                final isActive = isWaiting || isNextInLine || isServing;
                final positionLabel = isServing
                    ? 'Now serving'
                    : position == null
                    ? '—'
                    : '${_ordinalPosition(position)} in queue';
                final waitLabel = isServing
                    ? 'Now'
                    : isActive
                    ? '~$estimatedWaitMinutes min'
                    : '—';

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              color: Color(0xFF197B6D),
                              size: 19,
                            ),
                            SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                'Demo queue only. Token and estimates are '
                                'sample values and do not update live.',
                                style: TextStyle(
                                  color: Color(0xFF35635A),
                                  fontSize: 12,
                                  height: 1.45,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF117B6C),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'YOUR DEMO TOKEN',
                                    style: TextStyle(
                                      color: Color(0xFFD8EEE8),
                                      fontSize: 11,
                                      letterSpacing: 1,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                _QueueStatusBadge(status: ticket.status),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ticket.tokenNumber,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 42,
                                height: 1.05,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              switch (ticket.status) {
                                QueueStatus.waiting =>
                                  'Your place in the demo queue',
                                QueueStatus.nextInLine =>
                                  'You are next in line',
                                QueueStatus.serving => 'It is your turn',
                                QueueStatus.completed =>
                                  'Your visit is marked complete',
                                QueueStatus.cancelled =>
                                  'This demo queue entry was cancelled',
                              },
                              style: const TextStyle(
                                color: Color(0xFFD8EEE8),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      _ServingProgressCard(
                        currentlyServing: currentlyServing,
                        nextInLine: nextInLine,
                        currentPatientToken: ticket.tokenNumber,
                      ),
                      const SizedBox(height: 14),
                      Container(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEAF4F0),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(
                                    Icons.medical_services_outlined,
                                    color: Color(0xFF197B6D),
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        clinic.name,
                                        style: const TextStyle(
                                          color: Color(0xFF183B35),
                                          fontSize: 16,
                                          height: 1.25,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        clinic.specialty,
                                        style: const TextStyle(
                                          color: Color(0xFF197B6D),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 13),
                            const Divider(height: 1, color: Color(0xFFEDF1EF)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline_rounded,
                                  color: Color(0xFF648079),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    clinic.doctor,
                                    style: const TextStyle(
                                      color: Color(0xFF25463F),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFE8EEEB)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Queue overview',
                              style: TextStyle(
                                color: Color(0xFF183B35),
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: QueueInfo(
                                    icon: Icons.format_list_numbered_rounded,
                                    label: 'YOUR POSITION',
                                    value: positionLabel,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: QueueInfo(
                                    icon: Icons.groups_2_outlined,
                                    label: 'PATIENTS WAITING',
                                    value: '$waitingCount patients',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: QueueInfo(
                                    icon: Icons.people_alt_outlined,
                                    label: 'PATIENTS AHEAD',
                                    value: !isActive || position == null
                                        ? '—'
                                        : '${position - 1} patients',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: QueueInfo(
                                    icon: Icons.schedule_rounded,
                                    label: 'ESTIMATED WAIT',
                                    value: waitLabel,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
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
            child: StreamBuilder<List<QueueTicket>>(
              stream: queueDataSource.watchQueue(clinic),
              initialData: queueDataSource.queueForClinic(clinic),
              builder: (context, snapshot) {
                final activeTicket = queueDataSource.activeTicketForClinic(
                  clinic,
                );
                final currentTicket = _ticketWithToken(
                  snapshot.data ?? queueDataSource.queueForClinic(clinic),
                  widget.ticket.tokenNumber,
                );
                final canCancel =
                    activeTicket?.tokenNumber == widget.ticket.tokenNumber &&
                    (currentTicket?.status == QueueStatus.waiting ||
                        currentTicket?.status == QueueStatus.nextInLine);
                final buttonLabel = switch (currentTicket?.status) {
                  QueueStatus.waiting ||
                  QueueStatus.nextInLine => 'Cancel Queue',
                  QueueStatus.serving => 'Currently Serving',
                  QueueStatus.completed => 'Queue Completed',
                  QueueStatus.cancelled || null => 'Queue Cancelled',
                };
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFE9EFEC))),
                  ),
                  child: OutlinedButton.icon(
                    onPressed: canCancel
                        ? () => _confirmCancelQueue(activeTicket!)
                        : null,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF9B4949),
                      disabledForegroundColor: const Color(0xFF899692),
                      side: const BorderSide(color: Color(0xFFE4CFCD)),
                      minimumSize: const Size.fromHeight(48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    icon: const Icon(Icons.close_rounded, size: 18),
                    label: Text(buttonLabel),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

QueueTicket? _ticketWithToken(Iterable<QueueTicket> queue, String tokenNumber) {
  for (final ticket in queue) {
    if (ticket.tokenNumber == tokenNumber) {
      return ticket;
    }
  }
  return null;
}

String _ordinalPosition(int position) {
  final finalDigits = position % 100;
  final suffix = finalDigits >= 11 && finalDigits <= 13
      ? 'th'
      : switch (position % 10) {
          1 => 'st',
          2 => 'nd',
          3 => 'rd',
          _ => 'th',
        };
  return '$position$suffix';
}

class _ServingProgressCard extends StatelessWidget {
  const _ServingProgressCard({
    required this.currentlyServing,
    required this.nextInLine,
    required this.currentPatientToken,
  });

  final QueueTicket? currentlyServing;
  final QueueTicket? nextInLine;
  final String currentPatientToken;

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
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Serving progress',
            style: TextStyle(
              color: Color(0xFF183B35),
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Demo queue order · not live',
            style: TextStyle(color: Color(0xFF52625D), fontSize: 12),
          ),
          const SizedBox(height: 14),
          _ProgressTicketRow(
            title: 'CURRENTLY SERVING',
            emptyLabel: 'No patient is being served',
            ticket: currentlyServing,
            isCurrentPatient:
                currentlyServing?.tokenNumber == currentPatientToken,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 20),
            child: Container(width: 2, height: 13, color: Color(0xFFD8E5E0)),
          ),
          _ProgressTicketRow(
            title: 'NEXT IN LINE',
            emptyLabel: 'No one is waiting next',
            ticket: nextInLine,
            isCurrentPatient: nextInLine?.tokenNumber == currentPatientToken,
          ),
        ],
      ),
    );
  }
}

class _ProgressTicketRow extends StatelessWidget {
  const _ProgressTicketRow({
    required this.title,
    required this.emptyLabel,
    required this.ticket,
    required this.isCurrentPatient,
  });

  final String title;
  final String emptyLabel;
  final QueueTicket? ticket;
  final bool isCurrentPatient;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isCurrentPatient
        ? const Color(0xFFEAF5F1)
        : const Color(0xFFF7F9F8);
    final borderColor = isCurrentPatient
        ? const Color(0xFF69AFA0)
        : const Color(0xFFE8EEEB);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: isCurrentPatient ? 1.3 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: isCurrentPatient ? const Color(0xFFD6ECE5) : Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              title == 'CURRENTLY SERVING'
                  ? Icons.medical_services_outlined
                  : Icons.arrow_downward_rounded,
              color: const Color(0xFF117B6C),
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF52625D),
                    fontSize: 9,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ticket?.patientName ?? emptyLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF183B35),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (ticket != null)
                Text(
                  ticket!.tokenNumber,
                  style: const TextStyle(
                    color: Color(0xFF117B6C),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              if (isCurrentPatient)
                const Text(
                  'YOU',
                  style: TextStyle(
                    color: Color(0xFF117B6C),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QueueStatusBadge extends StatelessWidget {
  const _QueueStatusBadge({required this.status});

  final QueueStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, foregroundColor, backgroundColor) = switch (status) {
      QueueStatus.waiting => (
        'Waiting',
        const Color(0xFFDAF5E9),
        const Color(0xFF2D8D7D),
      ),
      QueueStatus.serving => (
        'Currently Serving',
        const Color(0xFFE1F0FF),
        const Color(0xFF176D9A),
      ),
      QueueStatus.nextInLine => (
        'Next in line',
        const Color(0xFFDAF5E9),
        const Color(0xFF2D8D7D),
      ),
      QueueStatus.completed => (
        'Completed',
        const Color(0xFFE6EBE9),
        const Color(0xFF52625D),
      ),
      QueueStatus.cancelled => (
        'Cancelled',
        const Color(0xFFFFE6E3),
        const Color(0xFF8A5551),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: foregroundColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
