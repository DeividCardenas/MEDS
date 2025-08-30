/// Estados que maneja el BLoC de Dispense
abstract class DispenseState {}

/// Estado inicial
class DispenseInitial extends DispenseState {}

/// Estado cuando se está guardando el registro
class DispenseLoading extends DispenseState {}

/// Estado cuando el registro fue guardado correctamente
class DispenseSuccess extends DispenseState {}

/// Estado cuando ocurre un error
class DispenseError extends DispenseState {
  final String message;
  DispenseError(this.message);
}
