import 'package:equatable/equatable.dart';

class Medication extends Equatable {
  final String? id;
  final String code;
  final String name;
  final String activeIngredient;
  final String unit;
  final String category;
  final int stock; // <-- agregado
  final String batchNumber; // <-- agregado

  const Medication({
    this.id,
    required this.code,
    required this.name,
    required this.activeIngredient,
    required this.unit,
    required this.category,
    this.stock = 0, // valor por defecto
    this.batchNumber = '', // valor por defecto
  });

  @override
  List<Object?> get props =>
      [id, code, name, activeIngredient, unit, category, stock, batchNumber];

  Map<String, dynamic> toMap() => {
    'id': id,
    'code': code,
    'name': name,
    'active_ingredient': activeIngredient,
    'unit': unit,
    'category': category,
    'stock': stock,
    'batch_number': batchNumber,
    'created_at': DateTime.now().toIso8601String(),
  };

  factory Medication.fromMap(Map<String, dynamic> m) => Medication(
    id: m['id'],
    code: m['code'] ?? '',
    name: m['name'] ?? '',
    activeIngredient: m['active_ingredient'] ?? '',
    unit: m['unit'] ?? '',
    category: m['category'] ?? '',
    stock: m['stock'] ?? 0,
    batchNumber: m['batch_number'] ?? '',
  );
}
