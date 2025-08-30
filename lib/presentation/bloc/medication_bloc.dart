import 'package:flutter_bloc/flutter_bloc.dart';
import 'medication_event.dart';
import 'medication_state.dart';
import '../../domain/repositories/medication_repository.dart';
import '../../domain/entities/medication.dart';

class MedicationBloc extends Bloc<MedicationEvent, MedicationState> {
  final MedicationRepository repository;

  MedicationBloc(this.repository) : super(MedicationInitial()) {
    // Cargar medicamentos
    on<LoadMedicationsEvent>((event, emit) async {
      emit(MedicationLoading());
      try {
        final meds = await repository.getAll();
        emit(MedicationLoaded(meds));
      } catch (e) {
        emit(MedicationError('Error al cargar medicamentos: $e'));
      }
    });

    // Agregar medicamento
    on<AddMedicationEvent>((event, emit) async {
      emit(MedicationLoading());
      try {
        await repository.add(event.medication);
        final meds = await repository.getAll();
        emit(MedicationLoaded(meds));
      } catch (e) {
        emit(MedicationError('Error al agregar medicamento: $e'));
      }
    });

    // Actualizar medicamento
    on<UpdateMedicationEvent>((event, emit) async {
      emit(MedicationLoading());
      try {
        await repository.update(event.medication);
        final meds = await repository.getAll();
        emit(MedicationLoaded(meds));
      } catch (e) {
        emit(MedicationError('Error al actualizar medicamento: $e'));
      }
    });

    // Eliminar medicamento
    on<DeleteMedicationEvent>((event, emit) async {
      emit(MedicationLoading());
      try {
        // Ahora medicationId es String, no int
        await repository.delete(event.medicationId);
        final meds = await repository.getAll();
        emit(MedicationLoaded(meds));
      } catch (e) {
        emit(MedicationError('Error al eliminar medicamento: $e'));
      }
    });
  }
}
