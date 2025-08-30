import 'package:equatable/equatable.dart';
import 'prescription_item.dart';


class Prescription extends Equatable {
  final String id;
  final String patientId;
  final String prescriber;
  final DateTime issuedAt;
  final List<PrescriptionItem> items;


  const Prescription({required this.id, required this.patientId, required this.prescriber, required this.issuedAt, required this.items});


  @override
  List<Object?> get props => [id, patientId, prescriber, issuedAt, items];


  Map<String, dynamic> toMap() => {
    'id': id,
    'patient_id': patientId,
    'prescriber': prescriber,
    'issued_at': issuedAt.toIso8601String(),
  };


  factory Prescription.fromMap(Map<String, dynamic> m, List<PrescriptionItem> items) => Prescription(
    id: m['id'],
    patientId: m['patient_id'],
    prescriber: m['prescriber'] ?? '',
    issuedAt: DateTime.parse(m['issued_at']),
    items: items,
  );
}