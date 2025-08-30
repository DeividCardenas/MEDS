// lib/data/repositories/dispense_repository_impl.dart
import '../local/database_helper.dart';
import '../../domain/entities/dispense_record.dart';
import '../../domain/repositories/dispense_repository.dart';
import 'package:sqflite/sqflite.dart';

class DispenseRepositoryImpl implements DispenseRepository {
  final DatabaseHelper dbHelper;

  // Permite inyectar un DatabaseHelper (útil para testing). Si no se pasa, usa la instancia singleton.
  DispenseRepositoryImpl({DatabaseHelper? dbHelper}) : dbHelper = dbHelper ?? DatabaseHelper();

  @override
  Future<void> save(DispenseRecord record) async {
    final db = await dbHelper.database;
    await db.insert(
      'dispense_records',
      record.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<DispenseRecord>> getAll() async {
    final db = await dbHelper.database;
    final maps = await db.query('dispense_records', orderBy: 'dispensed_at DESC');
    return maps.map((m) => DispenseRecord.fromMap(m)).toList();
  }

  @override
  Future<List<DispenseRecord>> getByPatientId(String patientId) async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'dispense_records',
      where: 'patient_id = ?',
      whereArgs: [patientId],
      orderBy: 'dispensed_at DESC',
    );
    return maps.map((m) => DispenseRecord.fromMap(m)).toList();
  }

  @override
  Future<DispenseRecord?> getById(String id) async {
    final db = await dbHelper.database;
    final maps = await db.query('dispense_records', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return DispenseRecord.fromMap(maps.first);
  }
}
