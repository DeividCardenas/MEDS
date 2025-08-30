import '../../domain/entities/dispense_record.dart';

/// Eventos que maneja el BLoC de Dispense
abstract class DispenseEvent {}

/// Evento para guardar un registro de dispensación
class SaveDispenseEvent extends DispenseEvent {
  final DispenseRecord record;
  SaveDispenseEvent(this.record);
}
