import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;

  static const _databaseName = "inventory.db";
  static const _databaseVersion = 5; // ⬅️ Aumentamos versión

  DatabaseHelper._internal();

  static Database? _db;

  // Getter para obtener la base de datos
  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medications (
        id TEXT PRIMARY KEY,
        code TEXT,
        name TEXT NOT NULL,
        active_ingredient TEXT,
        unit TEXT,
        category TEXT,
        stock INTEGER DEFAULT 0,
        batch_number TEXT,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE medication_batches (
        id TEXT PRIMARY KEY,
        medication_id TEXT,
        lot_number TEXT,
        expiry_date TEXT,
        purchase_price REAL,
        quantity INTEGER,
        created_at TEXT,
        FOREIGN KEY(medication_id) REFERENCES medications(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE warehouses (
        id TEXT PRIMARY KEY,
        name TEXT,
        location TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE stock (
        id TEXT PRIMARY KEY,
        warehouse_id TEXT,
        batch_id TEXT,
        quantity INTEGER,
        UNIQUE(warehouse_id,batch_id),
        FOREIGN KEY(warehouse_id) REFERENCES warehouses(id),
        FOREIGN KEY(batch_id) REFERENCES medication_batches(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE patients (
        id TEXT PRIMARY KEY,
        national_id TEXT UNIQUE,
        name TEXT,
        dob TEXT,
        phone TEXT,
        address TEXT,
        metadata TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE prescriptions (
        id TEXT PRIMARY KEY,
        patient_id TEXT,
        prescriber TEXT,
        issued_at TEXT,
        FOREIGN KEY(patient_id) REFERENCES patients(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE prescription_items (
        id TEXT PRIMARY KEY,
        prescription_id TEXT,
        medication_id TEXT,
        dosage TEXT,
        qty INTEGER,
        FOREIGN KEY(prescription_id) REFERENCES prescriptions(id),
        FOREIGN KEY(medication_id) REFERENCES medications(id)
      )
    ''');

    /// ✅ Ahora la tabla dispense_records incluye medication_id, patient_name, warehouse_id
    await db.execute('''
      CREATE TABLE dispense_records (
        id TEXT PRIMARY KEY,
        medication_id TEXT,
        batch_id TEXT,
        patient_id TEXT,
        patient_name TEXT,
        qty INTEGER,
        warehouse_id TEXT,
        dispensed_by TEXT,
        dispensed_at TEXT,
        FOREIGN KEY(medication_id) REFERENCES medications(id),
        FOREIGN KEY(batch_id) REFERENCES medication_batches(id),
        FOREIGN KEY(patient_id) REFERENCES patients(id),
        FOREIGN KEY(warehouse_id) REFERENCES warehouses(id)
      )
    ''');

    await db.insert('warehouses', {
      'id': 'wh_main',
      'name': 'Almacén principal',
      'location': 'Sede central',
    });
  }

  /// 🚀 Corrige/migra bases antiguas
  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE medications ADD COLUMN stock INTEGER DEFAULT 0
      ''');
    }
    if (oldVersion < 4) {
      await db.execute('''
        ALTER TABLE medications ADD COLUMN batch_number TEXT
      ''');
    }
    if (oldVersion < 5) {
      // Creamos de nuevo dispense_records con los nuevos campos
      await db.execute('DROP TABLE IF EXISTS dispense_records');
      await db.execute('''
        CREATE TABLE dispense_records (
          id TEXT PRIMARY KEY,
          medication_id TEXT,
          batch_id TEXT,
          batch_number TEXT,
          patient_id TEXT,
          patient_name TEXT,
          prescription_id TEXT,
          warehouse_id TEXT,
          qty INTEGER,
          dispensed_by TEXT,
          dispensed_at TEXT,
          created_at TEXT,
          FOREIGN KEY(medication_id) REFERENCES medications(id),
          FOREIGN KEY(batch_id) REFERENCES medication_batches(id),
          FOREIGN KEY(patient_id) REFERENCES patients(id),
          FOREIGN KEY(prescription_id) REFERENCES prescripti
          ons(id),
          FOREIGN KEY(warehouse_id) REFERENCES warehouses(id)
        )
      ''');
    }
  }

  // ---------------- CRUD PARA MEDICATION ---------------- //

  Future<List<Map<String, dynamic>>> getMedications() async {
    final db = await database;
    return await db.query('medications', orderBy: 'name ASC');
  }

  Future<Map<String, dynamic>?> getMedicationById(String id) async {
    final db = await database;
    final res = await db.query('medications', where: 'id = ?', whereArgs: [id]);
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> insertMedication(Map<String, dynamic> medication) async {
    final db = await database;
    return await db.insert('medications', medication);
  }

  Future<int> updateMedication(String id, Map<String, dynamic> medication) async {
    final db = await database;
    return await db.update('medications', medication, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteMedication(String id) async {
    final db = await database;
    return await db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- BATCHES ---------------- //

  Future<List<Map<String, dynamic>>> getMedicationBatches(String medicationId) async {
    final db = await database;
    return await db.query(
      'medication_batches',
      where: 'medication_id = ?',
      whereArgs: [medicationId],
    );
  }

  Future<List<Map<String, dynamic>>> getAvailableBatchesFEFO(String medicationId) async {
    final db = await database;
    return await db.query(
      'medication_batches',
      where: 'medication_id = ?',
      whereArgs: [medicationId],
      orderBy: 'expiry_date ASC',
    );
  }

  Future close() async {
    final db = await database;
    db.close();
  }

  // Métodos para medication_batches
  Future<Map<String, dynamic>?> getMedicationBatchById(String batchId) async {
    final db = await database;
    final res = await db.query('medication_batches', where: 'id = ?', whereArgs: [batchId], limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> insertMedicationBatch(Map<String, dynamic> batchMap) async {
    final db = await database;
    return await db.insert('medication_batches', batchMap);
  }

  Future<int> updateMedicationBatch(String batchId, Map<String, dynamic> batchMap) async {
    final db = await database;
    return await db.update('medication_batches', batchMap, where: 'id = ?', whereArgs: [batchId]);
  }

  Future<int> deleteMedicationBatch(String batchId) async {
    final db = await database;
    await db.delete('stock', where: 'batch_id = ?', whereArgs: [batchId]);
    return await db.delete('medication_batches', where: 'id = ?', whereArgs: [batchId]);
  }

  // Métodos para stock (helpers)
  Future<Map<String, dynamic>?> getStockEntry(String warehouseId, String batchId) async {
    final db = await database;
    final res = await db.query('stock',
        where: 'warehouse_id = ? AND batch_id = ?', whereArgs: [warehouseId, batchId], limit: 1);
    return res.isNotEmpty ? res.first : null;
  }

  Future<int> insertStockEntry(Map<String, dynamic> stockMap) async {
    final db = await database;
    return await db.insert('stock', stockMap, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateStockEntry(String stockId, Map<String, dynamic> stockMap) async {
    final db = await database;
    return await db.update('stock', stockMap, where: 'id = ?', whereArgs: [stockId]);
  }

  // ---------------- REPORTES ---------------- //

  Future<List<Map<String, dynamic>>> getStockSummary() async {
    final db = await database;
    return await db.rawQuery('''
      SELECT m.id AS medication_id,
             m.name AS medication_name,
             IFNULL(SUM(s.quantity), 0) AS total_stock
      FROM medications m
      LEFT JOIN medication_batches b ON m.id = b.medication_id
      LEFT JOIN stock s ON b.id = s.batch_id
      GROUP BY m.id, m.name
      ORDER BY m.name ASC
    ''');
  }

  Future<List<Map<String, dynamic>>> getExpiringBatches(int days) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT b.id AS batch_id,
             m.name AS medication_name,
             b.lot_number,
             b.expiry_date,
             IFNULL(s.quantity, b.quantity) AS stock_qty
      FROM medication_batches b
      INNER JOIN medications m ON b.medication_id = m.id
      LEFT JOIN stock s ON b.id = s.batch_id
      WHERE date(b.expiry_date) <= date('now', '+$days day')
      ORDER BY b.expiry_date ASC
    ''');
  }

  Future<List<Map<String, dynamic>>> getConsumptionByPeriod(String start, String end) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT m.id AS medication_id,
             m.name AS medication_name,
             IFNULL(SUM(d.qty), 0) AS total_dispensed
      FROM dispense_records d
      INNER JOIN medication_batches b ON d.batch_id = b.id
      INNER JOIN medications m ON b.medication_id = m.id
      WHERE date(d.dispensed_at) BETWEEN date(?) AND date(?)
      GROUP BY m.id, m.name
      ORDER BY total_dispensed DESC
    ''', [start, end]);
  }
}
