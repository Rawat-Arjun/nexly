class Clinic {
  const Clinic({
    required this.name,
    required this.doctor,
    required this.specialty,
    required this.address,
    required this.distance,
    required this.waitingPatients,
    required this.waitMinutes,
    required this.isOpen,
  });

  final String name;
  final String doctor;
  final String specialty;
  final String address;
  final String distance;
  final int waitingPatients;
  final int waitMinutes;
  final bool isOpen;
}
