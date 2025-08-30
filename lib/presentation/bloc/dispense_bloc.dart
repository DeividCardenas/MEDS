import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/save_dispense_record.dart';
import '../../domain/usecases/decrement_stock_for_dispense.dart';
import 'dispense_event.dart';
import 'dispense_state.dart';

class DispenseBloc extends Bloc<DispenseEvent, DispenseState> {
  final SaveDispenseRecord saveDispenseRecord;
  final DecrementStockForDispense decrementStock;

  DispenseBloc({
    required this.saveDispenseRecord,
    required this.decrementStock,
  }) : super(DispenseInitial()) {
    on<SaveDispenseEvent>(_onSaveDispense);
  }

  Future<void> _onSaveDispense(
      SaveDispenseEvent event, Emitter<DispenseState> emit) async {
    emit(DispenseLoading());

    try {
      // Guardar el registro en base de datos
      await saveDispenseRecord(event.record);

      // Actualizar stock
      await decrementStock(
        event.record.medicationId,
        event.record.quantity,
        event.record.warehouseId,
      );

      emit(DispenseSuccess());
    } catch (e) {
      emit(DispenseError('Error al guardar el registro: $e'));
    }
  }
}
