// lib/domain/entities/dispense_record.dart
import 'package:equatable/equatable.dart';

class DispenseRecord extends Equatable {
  final String? id;
  final String medicationId;
  final String? batchNumber;
  final String? patientId;
  final String? patientName;
  final int quantity;
  final String warehouseId;
  final DateTime dispensedAt;

  const DispenseRecord({
    this.id,
    required this.medicationId,
    this.batchNumber,
    this.patientId,
    this.patientName,
    required this.quantity,
    required this.warehouseId,
    required this.dispensedAt,
  });

  @override
  List<Object?> get props => [
    id,
    medicationId,
    batchNumber,
    patientId,
    patientName,
    quantity,
    warehouseId,
    dispensedAt,
  ];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'batch_number': batchNumber,
      'patient_id': patientId,
      'patient_name': patientName,
      'quantity': quantity,
      'warehouse_id': warehouseId,
      // En tu repo usas 'dispensed_at' en las queries, lo mapeo así.
      'dispensed_at': dispensedAt.toIso8601String(),
      'created_at': DateTime.now().toIso8601String(),
    };
  }

  factory DispenseRecord.fromMap(Map<String, dynamic> m) {
    DateTime parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is DateTime) return v;
      try {
        return DateTime.parse(v.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    return DispenseRecord(
      id: m['id']?.toString(),
      medicationId: m['medication_id']?.toString() ?? '',
      batchNumber: m['batch_number']?.toString(),
      patientId: m['patient_id']?.toString(),
      patientName: m['patient_name']?.toString(),
      quantity: (m['quantity'] is int) ? m['quantity'] as int : int.tryParse(m['quantity']?.toString() ?? '0') ?? 0,
      warehouseId: m['warehouse_id']?.toString() ?? '',
      dispensedAt: parseDate(m['dispensed_at'] ?? m['date'] ?? m['created_at']),
    );
  }

  DispenseRecord copyWith({
    String? id,
    String? medicationId,
    String? batchNumber,
    String? patientId,
    String? patientName,
    int? quantity,
    String? warehouseId,
    DateTime? dispensedAt,
  }) {
    return DispenseRecord(
      id: id ?? this.id,
      medicationId: medicationId ?? this.medicationId,
      batchNumber: batchNumber ?? this.batchNumber,
      patientId: patientId ?? this.patientId,
      patientName: patientName ?? this.patientName,
      quantity: quantity ?? this.quantity,
      warehouseId: warehouseId ?? this.warehouseId,
      dispensedAt: dispensedAt ?? this.dispensedAt,
    );
  }
}
