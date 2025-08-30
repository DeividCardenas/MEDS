// lib/domain/repositories/stock_repository.dart
import '../../domain/entities/medication_batch.dart';

abstract class StockRepository {
  Future<int> getTotalStockForMedication(String medicationId);
  Future<void> decrementBatch(String batchId, int qty);
  Future<void> addStockToBatch(String warehouseId, String batchId, int qty);
  Future<void> transferStock(String fromWarehouseId, String toWarehouseId, String batchId, int qty);

  /// Decrementa `qty` unidades del medicamento `medicationId` en `warehouseId`
  /// usando batches FEFO en una transacción atómica.
  Future<List<Map<String, dynamic>>> decrementStockForMedication(String medicationId, int qty, String warehouseId);

  // ----- CRUD para batches (lotes) -----
  Future<List<MedicationBatch>> getBatchesByMedication(String medicationId);
  Future<MedicationBatch?> getBatchById(String batchId);
  Future<void> createBatch(MedicationBatch batch);
  Future<void> updateBatch(MedicationBatch batch);
  Future<void> deleteBatch(String batchId);
}
