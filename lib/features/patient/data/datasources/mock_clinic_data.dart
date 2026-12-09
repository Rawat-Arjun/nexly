import '../../domain/entities/clinic.dart';

const mockClinicData = <Clinic>[
  Clinic(
    name: 'Sanjeevani Family Clinic',
    doctor: 'Dr. Meera Kulkarni',
    specialty: 'General Physician',
    address: 'Baner Road, Pune',
    distance: '0.8 km',
    waitingPatients: 4,
    waitMinutes: 20,
    isOpen: true,
  ),
  Clinic(
    name: 'The Smile Studio',
    doctor: 'Dr. Rohan Desai',
    specialty: 'Dentist',
    address: 'Aundh, Pune',
    distance: '1.6 km',
    waitingPatients: 2,
    waitMinutes: 15,
    isOpen: true,
  ),
  Clinic(
    name: 'ClearSkin Dermatology',
    doctor: 'Dr. Ananya Shah',
    specialty: 'Dermatologist',
    address: 'Balewadi High Street, Pune',
    distance: '2.4 km',
    waitingPatients: 0,
    waitMinutes: 0,
    isOpen: false,
  ),
];
