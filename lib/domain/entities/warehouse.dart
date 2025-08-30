import 'package:equatable/equatable.dart';


class Warehouse extends Equatable {
  final String id;
  final String name;
  final String location;
  const Warehouse({required this.id, required this.name, required this.location});
  @override
  List<Object?> get props => [id, name, location];


  factory Warehouse.fromMap(Map<String, dynamic> m) => Warehouse(id: m['id'], name: m['name'] ?? '', location: m['location'] ?? '');
  Map<String, dynamic> toMap() => {'id': id, 'name': name, 'location': location};
}