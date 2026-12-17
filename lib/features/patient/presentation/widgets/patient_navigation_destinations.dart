import 'package:flutter/material.dart';

import '../../../../app/widgets/app_bottom_navigation.dart';

const patientNavigationDestinations = <AppNavigationDestination>[
  AppNavigationDestination(icon: Icons.home_rounded, label: 'Home'),
  AppNavigationDestination(
    icon: Icons.confirmation_number_outlined,
    label: 'My Queue',
  ),
  AppNavigationDestination(icon: Icons.receipt_long_outlined, label: 'History'),
  AppNavigationDestination(
    icon: Icons.person_outline_rounded,
    label: 'Profile',
  ),
];
