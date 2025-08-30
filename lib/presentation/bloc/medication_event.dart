import 'package:equatable/equatable.dart';
import '../../domain/entities/medication.dart';

abstract class MedicationEvent extends Equatable {
  const MedicationEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para cargar todos los medicamentos
class LoadMedicationsEvent extends MedicationEvent {}

/// Evento para agregar un nuevo medicamento
class AddMedicationEvent extends MedicationEvent {
  final Medication medication;

  const AddMedicationEvent(this.medication);

  @override
  List<Object?> get props => [medication];
}

/// Evento para actualizar un medicamento existente
class UpdateMedicationEvent extends MedicationEvent {
  final Medication medication;

  const UpdateMedicationEvent(this.medication);

  @override
  List<Object?> get props => [medication];
}

/// Evento para eliminar un medicamento
class DeleteMedicationEvent extends MedicationEvent {
  final String medicationId; // <-- cambiado a String

  const DeleteMedicationEvent(this.medicationId);

  @override
  List<Object?> get props => [medicationId];
}
