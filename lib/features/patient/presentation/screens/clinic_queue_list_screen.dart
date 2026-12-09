import 'package:flutter/material.dart';

import '../../data/datasources/mock_queue_data_source.dart';
import '../../domain/entities/clinic.dart';
import '../../domain/entities/queue_ticket.dart';
import 'patient_queue_status_screen.dart';

class ClinicQueueListScreen extends StatefulWidget {
  const ClinicQueueListScreen({
    required this.clinic,
    required this.queueDataSource,
    super.key,
  });

  final Clinic clinic;
  final MockQueueDataSource queueDataSource;

  @override
  State<ClinicQueueListScreen> createState() => _ClinicQueueListScreenState();
}

class _ClinicQueueListScreenState extends State<ClinicQueueListScreen> {
  bool _isJoining = false;

  Future<void> _joinQueue() async {
    final activeTicket = widget.queueDataSource.activeTicketForClinic(
      widget.clinic,
    );
    if (activeTicket != null) {
      _openQueueStatus(activeTicket);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Join this clinic queue?'),
        content: Text(
          'Join ${widget.clinic.name} with an estimated wait of '
          '~${widget.clinic.waitMinutes} min? This is demo data, not a live '
          'estimate.',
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

    setState(() => _isJoining = true);
    try {
      final ticket = await widget.queueDataSource.joinQueue(widget.clinic);
      if (!mounted) {
        return;
      }

      setState(() => _isJoining = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${ticket.tokenNumber} added to the queue.')),
        );
    } on StateError catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _isJoining = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message.toString())));
    }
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
    final clinic = widget.clinic;
    final queueDataSource = widget.queueDataSource;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6F8F6),
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Clinic Queue',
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
            child: SizedBox.expand(
              child: StreamBuilder<List<QueueTicket>>(
                stream: queueDataSource.watchQueue(clinic),
                initialData: queueDataSource.activeQueueForClinic(clinic),
                builder: (context, _) {
                  final queue = queueDataSource.activeQueueForClinic(clinic);
                  final waitingCount = queueDataSource.waitingCountFor(clinic);
                  final estimatedWaitMinutes = queueDataSource
                      .estimatedWaitMinutesForQueue(clinic);
                  final currentlyServing = queueDataSource.currentlyServingFor(
                    clinic,
                  );
                  final activeTicket = queueDataSource.activeTicketForClinic(
                    clinic,
                  );

                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            Text(
                              clinic.name,
                              style: const TextStyle(
                                color: Color(0xFF183B35),
                                fontSize: 23,
                                height: 1.2,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Dr. ${clinic.doctor.replaceFirst(RegExp(r'^Dr\.\s*'), '')}',
                              style: const TextStyle(
                                color: Color(0xFF52625D),
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 16),
                            _QueueSummaryCard(
                              waitingCount: waitingCount,
                              estimatedWaitMinutes: estimatedWaitMinutes,
                              currentlyServing: currentlyServing,
                            ),
                            const SizedBox(height: 22),
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Patients in queue',
                                    style: TextStyle(
                                      color: Color(0xFF183B35),
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Text(
                                  '$waitingCount waiting',
                                  style: const TextStyle(
                                    color: Color(0xFF52625D),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (!clinic.isOpen)
                              const _QueueEmptyState(
                                icon: Icons.lock_outline_rounded,
                                title: 'Queue unavailable',
                                message: 'This clinic is currently closed.',
                              )
                            else if (queue.isEmpty)
                              const _QueueEmptyState(
                                icon: Icons.people_outline_rounded,
                                title: 'No patients yet',
                                message:
                                    'Join the queue to be the first patient.',
                              )
                            else
                              ..._buildPatientCards(queue, activeTicket),
                          ]),
                        ),
                      ),
                    ],
                  );
                },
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
            child: StreamBuilder<List<QueueTicket>>(
              stream: queueDataSource.watchQueue(clinic),
              initialData: queueDataSource.queueForClinic(clinic),
              builder: (context, snapshot) {
                final activeTicket = queueDataSource.activeTicketForClinic(
                  clinic,
                );
                final isClosed = !clinic.isOpen;
                final label = _isJoining
                    ? 'Joining...'
                    : isClosed
                    ? 'Clinic Closed'
                    : activeTicket == null
                    ? 'Join Queue'
                    : 'View My Queue';

                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFE9EFEC))),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Demo queue · positions are based on this list',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF52625D),
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 9),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton(
                          onPressed: _isJoining || isClosed
                              ? null
                              : activeTicket == null
                              ? _joinQueue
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
                          child: _isJoining
                              ? const SizedBox.square(
                                  dimension: 21,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(label),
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
    );
  }

  List<Widget> _buildPatientCards(
    List<QueueTicket> queue,
    QueueTicket? activeTicket,
  ) {
    var waitingPosition = 0;
    return queue.map((ticket) {
      final isServing = ticket.status == QueueStatus.serving;
      final positionLabel = isServing ? 'Now' : '${++waitingPosition}';
      final isCurrentPatient = ticket.tokenNumber == activeTicket?.tokenNumber;

      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _QueuePatientCard(
          ticket: ticket,
          positionLabel: positionLabel,
          isCurrentPatient: isCurrentPatient,
          onTap: isCurrentPatient ? () => _openQueueStatus(ticket) : null,
        ),
      );
    }).toList();
  }
}

class _QueueSummaryCard extends StatelessWidget {
  const _QueueSummaryCard({
    required this.waitingCount,
    required this.estimatedWaitMinutes,
    required this.currentlyServing,
  });

  final int waitingCount;
  final int? estimatedWaitMinutes;
  final QueueTicket? currentlyServing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF117B6C),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1B173B35),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF2D8D7D),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.groups_2_outlined,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$waitingCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'patients waiting',
                  style: TextStyle(
                    color: Color(0xFFE5F3EF),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      color: Color(0xFFD8EEE8),
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        estimatedWaitMinutes == null
                            ? 'Wait unavailable'
                            : estimatedWaitMinutes == 0
                            ? 'No wait estimate'
                            : '~$estimatedWaitMinutes min estimated wait',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFE5F3EF),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (currentlyServing != null)
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D8D7D),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'NOW SERVING',
                      style: TextStyle(
                        color: Color(0xFFD8EEE8),
                        fontSize: 9,
                        letterSpacing: 0.4,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      currentlyServing!.tokenNumber,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QueuePatientCard extends StatelessWidget {
  const _QueuePatientCard({
    required this.ticket,
    required this.positionLabel,
    required this.isCurrentPatient,
    this.onTap,
  });

  final QueueTicket ticket;
  final String positionLabel;
  final bool isCurrentPatient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isServing = ticket.status == QueueStatus.serving;
    final statusLabel = switch (ticket.status) {
      QueueStatus.waiting => 'Waiting',
      QueueStatus.nextInLine => 'Next in Line',
      QueueStatus.serving => 'Currently Serving',
      QueueStatus.completed => 'Completed',
      QueueStatus.cancelled => 'Cancelled',
    };
    final cardColor = isCurrentPatient ? const Color(0xFFEAF5F1) : Colors.white;
    final borderColor = isCurrentPatient
        ? const Color(0xFF61A99A)
        : const Color(0xFFE2EAE7);

    return Material(
      color: cardColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: isCurrentPatient ? 1.4 : 1,
            ),
            boxShadow: isCurrentPatient
                ? const [
                    BoxShadow(
                      color: Color(0x16117B6C),
                      blurRadius: 11,
                      offset: Offset(0, 4),
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0x08173B35),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isServing
                      ? const Color(0xFF176D9A)
                      : const Color(0xFFE2F0EB),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  positionLabel,
                  style: TextStyle(
                    color: isServing ? Colors.white : const Color(0xFF176F62),
                    fontSize: isServing ? 10 : 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.patientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF183B35),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      ticket.tokenNumber,
                      style: const TextStyle(
                        color: Color(0xFF176F62),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (isCurrentPatient)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF117B6C),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'YOU',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  if (isCurrentPatient) const SizedBox(height: 5),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: isServing
                          ? const Color(0xFF176D9A)
                          : const Color(0xFF52625D),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QueueEmptyState extends StatelessWidget {
  const _QueueEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2EAE7)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF117B6C), size: 28),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF183B35),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF52625D), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
