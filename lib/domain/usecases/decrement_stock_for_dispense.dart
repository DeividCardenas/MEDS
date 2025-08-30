// lib/domain/usecases/decrement_stock_for_dispense.dart
import '../repositories/stock_repository.dart';
import '../repositories/medication_repository.dart';

class DecrementStockForDispense {
  final StockRepository stockRepo;
  final MedicationRepository medRepo;
  DecrementStockForDispense(this.stockRepo, this.medRepo);

  /// Retorna la lista de lotes consumidos: [{'batchId': String, 'qty': int}, ...]
  Future<List<Map<String, dynamic>>> call(String medicationId, int qty, String warehouseId) async {
    final consumed = await stockRepo.decrementStockForMedication(medicationId, qty, warehouseId);
    return consumed;
  }
}
