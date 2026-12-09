import 'package:flutter/material.dart';

import '../../data/datasources/mock_queue_data_source.dart';
import '../../domain/entities/clinic.dart';
import 'patient_queue_status_screen.dart';
import '../widgets/queue_info.dart';

class ClinicDetailsScreen extends StatefulWidget {
  const ClinicDetailsScreen({required this.clinic, super.key});

  final Clinic clinic;

  @override
  State<ClinicDetailsScreen> createState() => _ClinicDetailsScreenState();
}

class _ClinicDetailsScreenState extends State<ClinicDetailsScreen> {
  final _queueDataSource = const MockQueueDataSource();

  Clinic get clinic => widget.clinic;

  Future<void> _confirmAndJoinQueue() async {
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
              'Estimated wait: ~${clinic.waitMinutes} min',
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

    final ticket = await _queueDataSource.joinQueue(clinic);
    if (!mounted) {
      return;
    }

    Navigator.of(context, rootNavigator: true).pop();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PatientQueueStatusScreen(ticket: ticket),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = clinic.isOpen
        ? const Color(0xFF16836F)
        : const Color(0xFF899692);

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
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF4F0),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.medical_services_outlined,
                                color: Color(0xFF197B6D),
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
                            color: Color(0xFF183B35),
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
                            color: const Color(0xFFEAF4F0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            clinic.specialty,
                            style: const TextStyle(
                              color: Color(0xFF197B6D),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          child: Divider(height: 1, color: Color(0xFFEDF1EF)),
                        ),
                        const Row(
                          children: [
                            Icon(
                              Icons.person_outline_rounded,
                              color: Color(0xFF648079),
                              size: 20,
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Consulting doctor',
                              style: TextStyle(
                                color: Color(0xFF83938E),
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
                              color: Color(0xFF25463F),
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
                        const Text(
                          'Queue right now',
                          style: TextStyle(
                            color: Color(0xFF183B35),
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          clinic.isOpen
                              ? 'Current estimates for this clinic'
                              : 'Queue estimates are unavailable while closed',
                          style: const TextStyle(
                            color: Color(0xFF7C8D89),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: QueueInfo(
                                icon: Icons.people_alt_outlined,
                                label: 'IN THE QUEUE',
                                value: clinic.isOpen
                                    ? '${clinic.waitingPatients} patients'
                                    : 'Queue unavailable',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: QueueInfo(
                                icon: Icons.schedule_rounded,
                                label: 'EST. WAIT',
                                value: clinic.isOpen
                                    ? '~${clinic.waitMinutes} min'
                                    : 'Check later',
                              ),
                            ),
                          ],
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
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton(
                      onPressed: clinic.isOpen ? _confirmAndJoinQueue : null,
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
                      child: const Text('Join Queue'),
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
              color: const Color(0xFFEAF4F0),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: Color(0xFF197B6D),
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
                  style: TextStyle(color: Color(0xFF83938E), fontSize: 12),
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
