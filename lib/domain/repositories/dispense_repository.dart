// lib/domain/repositories/dispense_repository.dart
import '../entities/dispense_record.dart';

abstract class DispenseRepository {
  /// Guarda un registro de dispensación.
  Future<void> save(DispenseRecord record);

  /// Obtiene todos los registros de dispensación.
  Future<List<DispenseRecord>> getAll();

  /// Obtiene registros por paciente.
  Future<List<DispenseRecord>> getByPatientId(String patientId);

  /// Obtiene un registro por su id.
  Future<DispenseRecord?> getById(String id);
}
