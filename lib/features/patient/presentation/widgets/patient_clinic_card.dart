import 'package:flutter/material.dart';

import '../../domain/entities/patient_clinic.dart';

class PatientClinicCard extends StatelessWidget {
  const PatientClinicCard({
    required this.clinic,
    required this.onTap,
    super.key,
  });

  final PatientClinic clinic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final specialties = clinic.doctors
        .map((doctor) => doctor.specialization)
        .toSet()
        .join(' · ');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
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
                      clinic.city,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF768782),
                        fontSize: 12,
                      ),
                    ),
                    if (specialties.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        specialties,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF52625D),
                          fontSize: 11,
                        ),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      '${clinic.doctors.length} '
                      '${clinic.doctors.length == 1 ? 'doctor' : 'doctors'}',
                      style: const TextStyle(
                        color: Color(0xFF648079),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Color(0xFF81918C),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
