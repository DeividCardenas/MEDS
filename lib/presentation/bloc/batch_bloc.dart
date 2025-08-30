import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../domain/entities/medication_batch.dart';

/// --- Eventos ---
abstract class BatchEvent {}

class LoadBatchesByMedication extends BatchEvent {
  final String medicationId;
  LoadBatchesByMedication(this.medicationId);
}

class CreateBatchEvent extends BatchEvent {
  final MedicationBatch batch;
  CreateBatchEvent(this.batch);
}

class UpdateBatchEvent extends BatchEvent {
  final MedicationBatch batch;
  UpdateBatchEvent(this.batch);
}

class DeleteBatchEvent extends BatchEvent {
  final String batchId;
  DeleteBatchEvent(this.batchId);
}

/// --- Estados ---
abstract class BatchState {}

class BatchInitial extends BatchState {}

class BatchLoading extends BatchState {}

class BatchLoaded extends BatchState {
  final List<MedicationBatch> batches;
  BatchLoaded(this.batches);
}

class BatchError extends BatchState {
  final String message;
  BatchError(this.message);
}

/// --- Bloc ---
class BatchBloc extends Bloc<BatchEvent, BatchState> {
  final StockRepository stockRepository;

  BatchBloc({required this.stockRepository}) : super(BatchInitial()) {
    on<LoadBatchesByMedication>(_onLoadBatchesByMedication);
    on<CreateBatchEvent>(_onCreateBatch);
    on<UpdateBatchEvent>(_onUpdateBatch);
    on<DeleteBatchEvent>(_onDeleteBatch);
  }

  Future<void> _onLoadBatchesByMedication(
      LoadBatchesByMedication event, Emitter<BatchState> emit) async {
    emit(BatchLoading());
    try {
      final batches = await stockRepository.getBatchesByMedication(event.medicationId);
      emit(BatchLoaded(batches));
    } catch (e) {
      emit(BatchError(e.toString()));
    }
  }

  Future<void> _onCreateBatch(CreateBatchEvent event, Emitter<BatchState> emit) async {
    try {
      await stockRepository.createBatch(event.batch);
      // 🔄 recarga la lista después de crear
      add(LoadBatchesByMedication(event.batch.medicationId));
    } catch (e) {
      emit(BatchError(e.toString()));
    }
  }

  Future<void> _onUpdateBatch(UpdateBatchEvent event, Emitter<BatchState> emit) async {
    try {
      await stockRepository.updateBatch(event.batch);
      add(LoadBatchesByMedication(event.batch.medicationId));
    } catch (e) {
      emit(BatchError(e.toString()));
    }
  }

  Future<void> _onDeleteBatch(DeleteBatchEvent event, Emitter<BatchState> emit) async {
    try {
      final batch = await stockRepository.getBatchById(event.batchId);
      if (batch != null) {
        await stockRepository.deleteBatch(event.batchId);
        add(LoadBatchesByMedication(batch.medicationId));
      }
    } catch (e) {
      emit(BatchError(e.toString()));
    }
  }
}
