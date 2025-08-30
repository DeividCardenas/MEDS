// lib/domain/usecases/save_dispense_record.dart
import '../entities/dispense_record.dart';
import '../repositories/dispense_repository.dart';

class SaveDispenseRecord {
  final DispenseRepository repo;
  SaveDispenseRecord(this.repo);

  Future<void> call(DispenseRecord r) async => await repo.save(r);
}
