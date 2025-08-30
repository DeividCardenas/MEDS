// lib/presentation/pages/batches/batch_list_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/medication.dart';
import '../../domain/entities/medication_batch.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../presentation/bloc/medication_bloc.dart';
import '../../presentation/bloc/medication_event.dart';
import '../../presentation/bloc/medication_state.dart';
import 'batch_form_page.dart';

class BatchListPage extends StatefulWidget {
  /// Si pasas [medication] la lista mostrará sólo los lotes de ese medicamento.
  final Medication? medication;
  const BatchListPage({Key? key, this.medication}) : super(key: key);

  @override
  State<BatchListPage> createState() => _BatchListPageState();
}

class _BatchListPageState extends State<BatchListPage> {
  Medication? _selectedMedication;
  List<MedicationBatch> _batches = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedMedication = widget.medication;
    // Si no viene una medication precargada, intentamos cargar lista de medicamentos en el UI
    if (_selectedMedication != null) {
      _loadBatches();
    } else {
      // Si el MedicationBloc ya está cargado con medicamentos, seleccionamos el primero por defecto opcionalmente
      final medState = context.read<MedicationBloc>().state;
      if (medState is MedicationLoaded && medState.medications.isNotEmpty) {
        _selectedMedication = medState.medications.first;
        _loadBatches();
      } else {
        // No cargado aún: dispatch para cargar
        try {
          context.read<MedicationBloc>().add(LoadMedicationsEvent());
        } catch (_) {}
      }
    }
  }

  Future<void> _loadBatches() async {
    if (_selectedMedication == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = context.read<StockRepository>();
      final list = await repo.getBatchesByMedication(_selectedMedication!.id!);
      setState(() {
        _batches = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _confirmDelete(MedicationBatch b) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar lote'),
        content: Text('¿Deseas eliminar el lote ${b.lotNumber}? Esto eliminará también el stock asociado.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (ok == true) {
      try {
        await context.read<StockRepository>().deleteBatch(b.id);
        _showSnack('Lote eliminado');
        await _loadBatches();
      } catch (e) {
        _showSnack('Error eliminando lote: $e');
      }
    }
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lotes de Medicamentos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBatches,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Selector de medicamento (si no fue pasado como parámetro)
            if (widget.medication == null) ...[
              BlocBuilder<MedicationBloc, MedicationState>(
                builder: (context, state) {
                  if (state is MedicationLoading) return const LinearProgressIndicator();
                  if (state is MedicationLoaded) {
                    final meds = state.medications;
                    return DropdownButtonFormField<Medication>(
                      value: _selectedMedication,
                      items: meds
                          .map((m) => DropdownMenuItem(value: m, child: Text('${m.name} — ${m.code}')))
                          .toList(),
                      onChanged: (m) => setState(() {
                        _selectedMedication = m;
                        _loadBatches();
                      }),
                      decoration: const InputDecoration(labelText: 'Medicamento', border: OutlineInputBorder()),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: 12),
            ],

            // Contenido
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                  ? Center(child: Text('Error: $_error'))
                  : _batches.isEmpty
                  ? const Center(child: Text('No hay lotes registrados'))
                  : ListView.builder(
                itemCount: _batches.length,
                itemBuilder: (context, i) {
                  final b = _batches[i];
                  final daysLeft = b.expiryDate != null ? b.expiryDate!.difference(DateTime.now()).inDays : null;
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: ListTile(
                      title: Text('Lote ${b.lotNumber}'),
                      subtitle: Text('Cant: ${b.quantity} • Vence: ${b.expiryDate?.toLocal().toIso8601String().split('T').first ?? "-"}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () async {
                              final changed = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(builder: (_) => BatchFormPage(batch: b)),
                              );
                              if (changed == true) await _loadBatches();
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(b),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => BatchFormPage(medication: _selectedMedication)),
          );
          if (result == true) await _loadBatches();
        },
        child: const Icon(Icons.add),
        tooltip: 'Agregar lote',
      ),
    );
  }
}
