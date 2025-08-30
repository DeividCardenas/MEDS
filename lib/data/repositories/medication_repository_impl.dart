import '../../domain/entities/medication.dart';
import '../../domain/repositories/medication_repository.dart';
import '../local/database_helper.dart';

class MedicationRepositoryImpl implements MedicationRepository {
  final DatabaseHelper databaseHelper;

  MedicationRepositoryImpl({required this.databaseHelper});

  @override
  Future<List<Medication>> getAll() async {
    final data = await databaseHelper.getMedications();
    return data.map((m) => Medication.fromMap(m)).toList();
  }

  @override
  Future<Medication?> getById(String id) async {
    final data = await databaseHelper.getMedicationById(id);
    return data != null ? Medication.fromMap(data) : null;
  }

  @override
  Future<void> add(Medication medication) async {
    final medMap = medication.toMap();

    // Genera un ID único si no existe
    if (medMap['id'] == null || (medMap['id'] as String).isEmpty) {
      medMap['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    }

    await databaseHelper.insertMedication(medMap);
  }

  @override
  Future<void> update(Medication medication) async {
    // Verificamos que el ID no sea nulo antes de actualizar
    if (medication.id == null || medication.id!.isEmpty) {
      throw Exception('No se puede actualizar: el ID del medicamento es nulo o vacío.');
    }

    final medMap = medication.toMap();
    await databaseHelper.updateMedication(medication.id!, medMap);
  }

  @override
  Future<void> delete(String id) async {
    await databaseHelper.deleteMedication(id);
  }

  @override
  Future<List<Medication>> getBatches(String medicationId) async {
    final data = await databaseHelper.getMedicationBatches(medicationId);
    return data.map((m) => Medication.fromMap(m)).toList();
  }

  @override
  Future<List<Medication>> getAvailableBatchesFEFO(String medicationId) async {
    final data = await databaseHelper.getAvailableBatchesFEFO(medicationId);
    return data.map((m) => Medication.fromMap(m)).toList();
  }
}
