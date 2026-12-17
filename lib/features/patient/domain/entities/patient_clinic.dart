class PatientClinic {
  const PatientClinic({
    required this.id,
    required this.name,
    required this.city,
    required this.averageConsultationTime,
    required this.doctors,
  });

  final String id;
  final String name;
  final String city;
  final num averageConsultationTime;
  final List<PatientDoctor> doctors;
}

class PatientDoctor {
  const PatientDoctor({
    required this.id,
    required this.name,
    required this.specialization,
    required this.averageConsultationTime,
  });

  final String id;
  final String name;
  final String specialization;
  final num averageConsultationTime;
}
