import 'package:flutter/material.dart';

import '../../domain/entities/queue_ticket.dart';
import '../widgets/queue_info.dart';

class PatientQueueStatusScreen extends StatefulWidget {
  const PatientQueueStatusScreen({required this.ticket, super.key});

  final QueueTicket ticket;

  @override
  State<PatientQueueStatusScreen> createState() =>
      _PatientQueueStatusScreenState();
}

class _PatientQueueStatusScreenState extends State<PatientQueueStatusScreen> {
  late QueueTicket _ticket;

  bool get _isWaiting => _ticket.status == QueueStatus.waiting;

  @override
  void initState() {
    super.initState();
    _ticket = widget.ticket;
  }

  Future<void> _confirmCancelQueue() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel this queue?'),
        content: Text(
          'Demo token ${_ticket.tokenNumber} will be marked as cancelled on '
          'this screen.',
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

    if (confirmed == true && mounted) {
      setState(() {
        _ticket = _ticket.copyWith(status: QueueStatus.cancelled);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final clinic = _ticket.clinic;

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
            child: SingleChildScrollView(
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
                            'Demo queue only. Token and estimates are sample '
                            'values and do not update live.',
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
                            _QueueStatusBadge(isWaiting: _isWaiting),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _ticket.tokenNumber,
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
                          _isWaiting
                              ? 'Your place in the demo queue'
                              : 'This demo queue entry was cancelled',
                          style: const TextStyle(
                            color: Color(0xFFD8EEE8),
                            fontSize: 13,
                          ),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                                value: '${_ticket.queuePosition}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: QueueInfo(
                                icon: Icons.people_alt_outlined,
                                label: 'PATIENTS AHEAD',
                                value: '${_ticket.patientsAhead} patients',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        QueueInfo(
                          icon: Icons.schedule_rounded,
                          label: 'ESTIMATED WAIT',
                          value: '~${_ticket.estimatedWaitMinutes} minutes',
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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE9EFEC))),
              ),
              child: OutlinedButton.icon(
                onPressed: _isWaiting ? _confirmCancelQueue : null,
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
                label: Text(_isWaiting ? 'Cancel Queue' : 'Queue Cancelled'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QueueStatusBadge extends StatelessWidget {
  const _QueueStatusBadge({required this.isWaiting});

  final bool isWaiting;

  @override
  Widget build(BuildContext context) {
    final foregroundColor = isWaiting
        ? const Color(0xFFDAF5E9)
        : const Color(0xFFFFE6E3);
    final backgroundColor = isWaiting
        ? const Color(0xFF2D8D7D)
        : const Color(0xFF8A5551);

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
            isWaiting ? 'Waiting' : 'Cancelled',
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
