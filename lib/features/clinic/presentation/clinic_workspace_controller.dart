import 'package:flutter/foundation.dart';

import '../../auth/domain/errors/api_failure.dart';
import '../../auth/domain/errors/auth_failure.dart';
import '../domain/entities/clinic_owner_clinic.dart';
import '../domain/repositories/clinic_management_repository.dart';

class ClinicWorkspaceController extends ChangeNotifier {
  ClinicWorkspaceController(this.repository);

  final ClinicManagementRepository repository;

  List<ClinicOwnerClinic> clinics = const [];
  ClinicOwnerClinic? selectedClinic;
  String? errorMessage;
  bool isLoading = true;
  int _loadGeneration = 0;

  Future<void> refreshClinics() async {
    final generation = ++_loadGeneration;
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final clinics = await repository.getOwnedClinics();
      if (generation != _loadGeneration) return;

      this.clinics = List.unmodifiable(clinics);
      selectedClinic = _selectedFrom(clinics, selectedClinic?.id);
    } on ApiFailure catch (failure) {
      if (generation != _loadGeneration) return;
      errorMessage = failure.message;
    } on AuthFailure catch (failure) {
      if (generation != _loadGeneration) return;
      errorMessage = failure.message;
    } finally {
      if (generation == _loadGeneration) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  void selectClinic(String clinicId) {
    for (final clinic in clinics) {
      if (clinic.id == clinicId) {
        selectedClinic = clinic;
        notifyListeners();
        return;
      }
    }
  }

  Future<ClinicOwnerClinic> createClinic({
    required String name,
    required String city,
    required num averageConsultationTime,
  }) async {
    final clinic = await repository.createClinic(
      name: name,
      city: city,
      averageConsultationTime: averageConsultationTime,
    );
    clinics = List.unmodifiable([...clinics, clinic]);
    selectedClinic = clinic;
    errorMessage = null;
    notifyListeners();
    return clinic;
  }

  Future<ClinicOwnerClinic> updateClinic({
    required String name,
    required String city,
    required num averageConsultationTime,
  }) async {
    final clinic = selectedClinic;
    if (clinic == null) {
      throw StateError('A clinic must be selected before updating it.');
    }

    final updated = await repository.updateClinic(
      clinic: clinic,
      name: name,
      city: city,
      averageConsultationTime: averageConsultationTime,
    );
    clinics = List.unmodifiable(
      clinics.map((item) => item.id == updated.id ? updated : item),
    );
    selectedClinic = updated;
    errorMessage = null;
    notifyListeners();
    return updated;
  }

  static ClinicOwnerClinic? _selectedFrom(
    List<ClinicOwnerClinic> clinics,
    String? selectedId,
  ) {
    if (selectedId != null) {
      for (final clinic in clinics) {
        if (clinic.id == selectedId) return clinic;
      }
    }
    for (final clinic in clinics) {
      if (clinic.isActive) return clinic;
    }
    return clinics.isEmpty ? null : clinics.first;
  }
}
