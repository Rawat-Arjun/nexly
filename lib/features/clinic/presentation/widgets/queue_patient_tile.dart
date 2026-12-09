import 'package:flutter/material.dart';

import '../../domain/entities/queue_patient.dart';

enum QueuePatientAction { giveEmergencyPriority, cancelToken }

class QueuePatientTile extends StatelessWidget {
  const QueuePatientTile({
    required this.patient,
    required this.onAction,
    super.key,
  });

  final QueuePatient patient;
  final ValueChanged<QueuePatientAction> onAction;

  @override
  Widget build(BuildContext context) {
    final (
      statusLabel,
      statusColor,
      statusBackground,
    ) = switch (patient.status) {
      QueuePatientStatus.waiting => (
        'Waiting',
        const Color(0xFF16836F),
        const Color(0xFFE8F5EF),
      ),
      QueuePatientStatus.serving => (
        'Serving',
        const Color(0xFF176D9A),
        const Color(0xFFE7F2F8),
      ),
      QueuePatientStatus.served => (
        'Served',
        const Color(0xFF648079),
        const Color(0xFFF0F4F2),
      ),
      QueuePatientStatus.noShow => (
        'No-show',
        const Color(0xFF94682C),
        const Color(0xFFFAF1E3),
      ),
      QueuePatientStatus.cancelled => (
        'Cancelled',
        const Color(0xFF8A5551),
        const Color(0xFFF8EDEC),
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EEEB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F6F4),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Text(
              patient.tokenNumber,
              style: const TextStyle(
                color: Color(0xFF176F62),
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.patientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF183B35),
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: statusBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (patient.hasEmergencyPriority)
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.emergency_rounded,
                            color: Color(0xFFB05A30),
                            size: 13,
                          ),
                          SizedBox(width: 2),
                          Text(
                            'Priority',
                            style: TextStyle(
                              color: Color(0xFFB05A30),
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (patient.status == QueuePatientStatus.waiting)
            PopupMenuButton<QueuePatientAction>(
              tooltip: 'Patient actions',
              onSelected: onAction,
              itemBuilder: (context) => [
                if (!patient.hasEmergencyPriority)
                  const PopupMenuItem(
                    value: QueuePatientAction.giveEmergencyPriority,
                    child: Text('Give Emergency Priority'),
                  ),
                const PopupMenuItem(
                  value: QueuePatientAction.cancelToken,
                  child: Text('Cancel patient token'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
