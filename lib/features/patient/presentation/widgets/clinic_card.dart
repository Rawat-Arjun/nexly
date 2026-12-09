import 'package:flutter/material.dart';

import '../../domain/entities/clinic.dart';

class ClinicCard extends StatelessWidget {
  const ClinicCard({
    required this.clinic,
    required this.waitingCount,
    required this.estimatedWaitMinutes,
    required this.onTap,
    super.key,
  });

  final Clinic clinic;
  final int? waitingCount;
  final int? estimatedWaitMinutes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor = clinic.isOpen
        ? const Color(0xFF16836F)
        : const Color(0xFF899692);
    final doctor = clinic.doctor.trim();
    final clinicSubtitle = doctor.isEmpty
        ? clinic.specialty
        : '${clinic.specialty} · $doctor';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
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
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF4F0),
                    borderRadius: BorderRadius.circular(14),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF183B35),
                          fontSize: 15,
                          height: 1.25,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        clinicSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF768782),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: clinic.isOpen
                        ? const Color(0xFFE8F5EF)
                        : const Color(0xFFF0F2F1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        clinic.isOpen ? 'Open' : 'Closed',
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 13),
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: Color(0xFF91A19C),
                  size: 15,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    clinic.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF74847F),
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  clinic.distance,
                  style: const TextStyle(
                    color: Color(0xFF74847F),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _QueuePreviewMetric(
                    icon: Icons.people_alt_outlined,
                    label: 'PATIENTS WAITING',
                    value: waitingCount == null
                        ? 'Unavailable'
                        : '$waitingCount patients',
                    caption: waitingCount == null ? 'Queue unavailable' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QueuePreviewMetric(
                    icon: Icons.schedule_rounded,
                    label: 'ESTIMATED WAIT',
                    value: estimatedWaitMinutes == null
                        ? 'Unavailable'
                        : estimatedWaitMinutes == 0
                        ? 'No wait'
                        : '~$estimatedWaitMinutes min',
                    caption: estimatedWaitMinutes == null
                        ? 'Check later'
                        : 'sample estimate',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton(
                onPressed: onTap,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF117B6C),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('View Queue'),
                    SizedBox(width: 7),
                    Icon(Icons.arrow_forward_rounded, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueuePreviewMetric extends StatelessWidget {
  const _QueuePreviewMetric({
    required this.icon,
    required this.label,
    required this.value,
    this.caption,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 82),
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F7F5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE0ECE7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: const Color(0xFF117B6C)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF52625D),
                    fontSize: 9,
                    letterSpacing: 0.3,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF183B35),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 3),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFF52625D), fontSize: 10),
            ),
          ],
        ],
      ),
    );
  }
}
