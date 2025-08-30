import '../entities/medication.dart';

abstract class MedicationRepository {
  Future<List<Medication>> getAll();
  Future<Medication?> getById(String id);
  Future<void> add(Medication medication);
  Future<void> update(Medication medication);
  Future<void> delete(String id); // ← Debe ser String
  Future<List<Medication>> getBatches(String medicationId);
  Future<List<Medication>> getAvailableBatchesFEFO(String medicationId);
}

