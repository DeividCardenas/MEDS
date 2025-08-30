import 'package:equatable/equatable.dart';


class Patient extends Equatable {
  final String id;
  final String nationalId;
  final String name;
  final String? dob;
  final String? phone;
  final String? address;


  const Patient({required this.id, required this.nationalId, required this.name, this.dob, this.phone, this.address});


  @override
  List<Object?> get props => [id, nationalId, name];


  Map<String, dynamic> toMap() => {
    'id': id,
    'national_id': nationalId,
    'name': name,
    'dob': dob,
    'phone': phone,
    'address': address,
  };


  factory Patient.fromMap(Map<String, dynamic> m) => Patient(
    id: m['id'],
    nationalId: m['national_id'] ?? '',
    name: m['name'] ?? '',
    dob: m['dob'],
    phone: m['phone'],
    address: m['address'],
  );
}