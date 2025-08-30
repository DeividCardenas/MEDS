// lib/data/repositories/stock_repository_impl.dart
import '../local/database_helper.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../domain/entities/medication_batch.dart';

class StockRepositoryImpl implements StockRepository {
  final DatabaseHelper dbHelper;

  /// Permite inyectar DatabaseHelper (útil para tests). Si no se pasa, usa la instancia singleton.
  StockRepositoryImpl({DatabaseHelper? dbHelper}) : dbHelper = dbHelper ?? DatabaseHelper();

  @override
  Future<int> getTotalStockForMedication(String medicationId) async {
    final db = await dbHelper.database;
    final res = await db.rawQuery('''
      SELECT SUM(s.quantity) as total FROM stock s
      JOIN medication_batches b ON b.id = s.batch_id
      WHERE b.medication_id = ?
    ''', [medicationId]);
    final total = res.isNotEmpty ? res.first['total'] : null;
    if (total == null) return 0;
    if (total is int) return total;
    return int.tryParse(total.toString()) ?? 0;
  }

  @override
  Future<void> decrementBatch(String batchId, int qty) async {
    final db = await dbHelper.database;
    final rows = await db.query('stock', where: 'batch_id = ? AND quantity > 0', whereArgs: [batchId], limit: 1);
    if (rows.isEmpty) throw Exception('No stock for batch $batchId');
    final row = rows.first;
    final current = (row['quantity'] is int) ? row['quantity'] as int : int.parse(row['quantity'].toString());
    if (current < qty) throw Exception('No suficiente en el batch');
    final newQty = current - qty;
    await db.update('stock', {'quantity': newQty}, where: 'id = ?', whereArgs: [row['id']]);
  }

  @override
  Future<void> addStockToBatch(String warehouseId, String batchId, int qty) async {
    final db = await dbHelper.database;
    final rows = await db.query('stock', where: 'warehouse_id = ? AND batch_id = ?', whereArgs: [warehouseId, batchId]);
    if (rows.isEmpty) {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      await db.insert('stock', {'id': id, 'warehouse_id': warehouseId, 'batch_id': batchId, 'quantity': qty});
    } else {
      final row = rows.first;
      final current = (row['quantity'] is int) ? row['quantity'] as int : int.parse(row['quantity'].toString());
      await db.update('stock', {'quantity': current + qty}, where: 'id = ?', whereArgs: [row['id']]);
    }
  }

  @override
  Future<void> transferStock(String fromWarehouseId, String toWarehouseId, String batchId, int qty) async {
    final db = await dbHelper.database;
    final rows = await db.query('stock', where: 'warehouse_id = ? AND batch_id = ?', whereArgs: [fromWarehouseId, batchId]);
    if (rows.isEmpty) throw Exception('No stock en origen');
    final row = rows.first;
    final current = (row['quantity'] is int) ? row['quantity'] as int : int.parse(row['quantity'].toString());
    if (current < qty) throw Exception('Stock insuficiente en origen');
    await db.update('stock', {'quantity': current - qty}, where: 'id = ?', whereArgs: [row['id']]);
    await addStockToBatch(toWarehouseId, batchId, qty);
  }

  @override
  Future<List<Map<String, dynamic>>> decrementStockForMedication(String medicationId, int qty, String warehouseId) async {
    final db = await dbHelper.database;

    return await db.transaction<List<Map<String, dynamic>>>((txn) async {
      int remaining = qty;
      final List<Map<String, dynamic>> consumed = [];

      final rows = await txn.rawQuery('''
        SELECT s.id as stock_id, s.batch_id, s.quantity, b.expiry_date
        FROM medication_batches b
        JOIN stock s ON s.batch_id = b.id
        WHERE b.medication_id = ? AND s.warehouse_id = ? AND s.quantity > 0
        ORDER BY CASE WHEN b.expiry_date IS NULL THEN 1 ELSE 0 END, b.expiry_date ASC
      ''', [medicationId, warehouseId]);

      for (final row in rows) {
        if (remaining <= 0) break;

        final stockId = row['stock_id'].toString();
        final batchId = row['batch_id'].toString();
        final currentQty = (row['quantity'] is int) ? row['quantity'] as int : int.parse(row['quantity'].toString());

        final take = currentQty >= remaining ? remaining : currentQty;
        final newQty = currentQty - take;

        await txn.update('stock', {'quantity': newQty}, where: 'id = ?', whereArgs: [stockId]);

        consumed.add({'batchId': batchId, 'qty': take});
        remaining -= take;
      }

      if (remaining > 0) {
        throw Exception('Stock insuficiente: faltan $remaining unidades (solicitadas $qty)');
      }

      return consumed;
    });
  }

  // ----------------- NUEVOS MÉTODOS PARA BATCHES -----------------

  @override
  Future<List<MedicationBatch>> getBatchesByMedication(String medicationId) async {
    final data = await dbHelper.getMedicationBatches(medicationId);
    return data.map((m) => MedicationBatch.fromMap(m)).toList();
  }

  @override
  Future<MedicationBatch?> getBatchById(String batchId) async {
    final m = await dbHelper.getMedicationBatchById(batchId);
    return m != null ? MedicationBatch.fromMap(m) : null;
  }

  @override
  Future<void> createBatch(MedicationBatch batch) async {
    final map = batch.toMap();
    if ((map['id'] == null) || (map['id'] as String).isEmpty) {
      map['id'] = DateTime.now().millisecondsSinceEpoch.toString();
    }
    await dbHelper.insertMedicationBatch(map);

    // Si el lote trae quantity > 0, creamos/actualizamos la fila en stock en el almacén principal
    if ((batch.quantity) > 0) {
      final existing = await dbHelper.getStockEntry('wh_main', map['id']);
      if (existing == null) {
        final stockRow = {
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'warehouse_id': 'wh_main',
          'batch_id': map['id'],
          'quantity': batch.quantity,
        };
        await dbHelper.insertStockEntry(stockRow);
      } else {
        // Actualizamos sumando la cantidad
        final current = (existing['quantity'] is int) ? existing['quantity'] as int : int.parse(existing['quantity'].toString());
        await dbHelper.updateStockEntry(existing['id'].toString(), {'quantity': current + batch.quantity});
      }
    }
  }

  @override
  Future<void> updateBatch(MedicationBatch batch) async {
    final map = batch.toMap();
    await dbHelper.updateMedicationBatch(batch.id, map);
  }

  @override
  Future<void> deleteBatch(String batchId) async {
    await dbHelper.deleteMedicationBatch(batchId);
  }
}
