import 'package:equatable/equatable.dart';


class MedicationBatch extends Equatable {
  final String id;
  final String medicationId;
  final String lotNumber;
  final DateTime? expiryDate;
  final double purchasePrice;
  final int quantity;


  const MedicationBatch({
    required this.id,
    required this.medicationId,
    required this.lotNumber,
    required this.expiryDate,
    required this.purchasePrice,
    required this.quantity,
  });


  @override
  List<Object?> get props => [id, medicationId, lotNumber, expiryDate, purchasePrice, quantity];


  Map<String, dynamic> toMap() => {
    'id': id,
    'medication_id': medicationId,
    'lot_number': lotNumber,
    'expiry_date': expiryDate?.toIso8601String(),
    'purchase_price': purchasePrice,
    'quantity': quantity,
    'created_at': DateTime.now().toIso8601String(),
  };


  factory MedicationBatch.fromMap(Map<String, dynamic> m) => MedicationBatch(
    id: m['id'],
    medicationId: m['medication_id'],
    lotNumber: m['lot_number'] ?? '',
    expiryDate: m['expiry_date'] != null ? DateTime.parse(m['expiry_date']) : null,
    purchasePrice: (m['purchase_price'] ?? 0).toDouble(),
    quantity: m['quantity'] ?? 0,
  );
}