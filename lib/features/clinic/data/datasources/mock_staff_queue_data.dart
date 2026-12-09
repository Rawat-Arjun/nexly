import '../../domain/entities/queue_patient.dart';

const mockStaffQueue = <QueuePatient>[
  QueuePatient(
    tokenNumber: 'A-001',
    patientName: 'Ananya Rao',
    status: QueuePatientStatus.served,
  ),
  QueuePatient(
    tokenNumber: 'A-002',
    patientName: 'Vikram Shah',
    status: QueuePatientStatus.served,
  ),
  QueuePatient(
    tokenNumber: 'A-003',
    patientName: 'Meera Joshi',
    status: QueuePatientStatus.serving,
  ),
  QueuePatient(
    tokenNumber: 'A-004',
    patientName: 'Kabir Desai',
    status: QueuePatientStatus.waiting,
  ),
  QueuePatient(
    tokenNumber: 'A-005',
    patientName: 'Sara Khan',
    status: QueuePatientStatus.waiting,
  ),
  QueuePatient(
    tokenNumber: 'A-006',
    patientName: 'Nikhil Patel',
    status: QueuePatientStatus.waiting,
  ),
  QueuePatient(
    tokenNumber: 'A-007',
    patientName: 'Tara Menon',
    status: QueuePatientStatus.waiting,
  ),
  QueuePatient(
    tokenNumber: 'A-008',
    patientName: 'Rohan Kulkarni',
    status: QueuePatientStatus.noShow,
  ),
];
