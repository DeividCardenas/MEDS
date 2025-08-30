import 'package:equatable/equatable.dart';

class PrescriptionItem extends Equatable {
  final String id;
  final String prescriptionId;
  final String medicationId;
  final String dosage;
  final int qty;

  const PrescriptionItem({
    required this.id,
    required this.prescriptionId,
    required this.medicationId,
    required this.dosage,
    required this.qty,
  });

  @override
  List<Object?> get props => [id, prescriptionId, medicationId, dosage, qty];

  Map<String, dynamic> toMap() => {
    'id': id,
    'prescription_id': prescriptionId,
    'medication_id': medicationId,
    'dosage': dosage,
    'qty': qty,
  };

  factory PrescriptionItem.fromMap(Map<String, dynamic> m) {
    // defensivo ante valores nulos/tipos inesperados
    final qtyValue = m['qty'];
    int qtyParsed;
    if (qtyValue is int) {
      qtyParsed = qtyValue;
    } else if (qtyValue is String) {
      qtyParsed = int.tryParse(qtyValue) ?? 0;
    } else {
      qtyParsed = 0;
    }

    return PrescriptionItem(
      id: m['id'] ?? '',
      prescriptionId: m['prescription_id'] ?? '',
      medicationId: m['medication_id'] ?? '',
      dosage: m['dosage'] ?? '',
      qty: qtyParsed,
    );
  }

  PrescriptionItem copyWith({
    String? id,
    String? prescriptionId,
    String? medicationId,
    String? dosage,
    int? qty,
  }) {
    return PrescriptionItem(
      id: id ?? this.id,
      prescriptionId: prescriptionId ?? this.prescriptionId,
      medicationId: medicationId ?? this.medicationId,
      dosage: dosage ?? this.dosage,
      qty: qty ?? this.qty,
    );
  }
}
