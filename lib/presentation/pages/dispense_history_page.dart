// lib/presentation/pages/dispense/dispense_history_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/dispense_record.dart';
import '../../domain/entities/medication.dart';
import '../../domain/repositories/dispense_repository.dart';
import '../../presentation/bloc/medication_bloc.dart';
import '../../presentation/bloc/medication_state.dart';

class DispenseHistoryPage extends StatefulWidget {
  const DispenseHistoryPage({Key? key}) : super(key: key);

  @override
  State<DispenseHistoryPage> createState() => _DispenseHistoryPageState();
}

class _DispenseHistoryPageState extends State<DispenseHistoryPage> {
  final TextEditingController _patientCtrl = TextEditingController();
  DateTimeRange? _range;
  Medication? _selectedMedication;

  List<DispenseRecord> _allRecords = [];
  List<DispenseRecord> _filtered = [];

  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }

  Future<void> _loadRecords() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final repo = context.read<DispenseRepository>();
      final records = await repo.getAll();
      setState(() {
        _allRecords = records;
        _applyFilters();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    final q = _patientCtrl.text.trim().toLowerCase();
    setState(() {
      _filtered = _allRecords.where((r) {
        if (_selectedMedication != null && r.medicationId != _selectedMedication!.id) return false;
        if (q.isNotEmpty) {
          final p = (r.patientName ?? r.patientId ?? '').toLowerCase();
          if (!p.contains(q)) return false;
        }
        if (_range != null) {
          final d = r.dispensedAt.toLocal();
          if (d.isBefore(_range!.start) || d.isAfter(_range!.end)) return false;
        }
        return true;
      }).toList();
    });
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
      initialDateRange: _range ?? DateTimeRange(start: now.subtract(const Duration(days: 30)), end: now),
    );
    if (picked != null) {
      setState(() => _range = picked);
      _applyFilters();
    }
  }

  void _clearFilters() {
    setState(() {
      _patientCtrl.clear();
      _range = null;
      _selectedMedication = null;
      _applyFilters();
    });
  }

  Widget _buildFilters() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _patientCtrl,
                decoration: const InputDecoration(
                  labelText: 'Paciente (nombre o ID)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => _applyFilters(),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: _pickRange,
              icon: const Icon(Icons.date_range),
              label: Text(_range == null ? 'Rango' : '${_range!.start.toLocal().toIso8601String().split('T').first} - ${_range!.end.toLocal().toIso8601String().split('T').first}'),
            ),
            const SizedBox(width: 8),
            IconButton(onPressed: _clearFilters, icon: const Icon(Icons.clear)),
          ],
        ),
        const SizedBox(height: 8),
        // Medication selector using MedicationBloc
        BlocBuilder<MedicationBloc, MedicationState>(builder: (context, state) {
          if (state is MedicationLoading) return const LinearProgressIndicator();
          if (state is MedicationLoaded) {
            final meds = state.medications;
            return DropdownButtonFormField<Medication>(
              value: _selectedMedication,
              items: [
                const DropdownMenuItem(value: null, child: Text('Todos')),
                ...meds.map((m) => DropdownMenuItem(value: m, child: Text('${m.name} — ${m.code}')))
              ],
              onChanged: (m) => setState(() {
                _selectedMedication = m;
                _applyFilters();
              }),
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Medicamento'),
            );
          }
          return const SizedBox.shrink();
        }),
      ],
    );
  }

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text('Error: $_error'));
    if (_filtered.isEmpty) return const Center(child: Text('No hay registros que coincidan'));

    return ListView.builder(
      itemCount: _filtered.length,
      itemBuilder: (context, i) {
        final r = _filtered[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text('${r.quantity} × ${r.medicationId}'),
            subtitle: Text('${r.patientName ?? r.patientId ?? "-"} • ${r.dispensedAt.toLocal().toIso8601String().split('T').first}'),
            trailing: IconButton(
              icon: const Icon(Icons.remove_red_eye),
              onPressed: () {
                // show detail dialog
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Detalle de dispensación'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Medicamento ID: ${r.medicationId}'),
                        Text('Lote: ${r.batchNumber ?? "-"}'),
                        Text('Paciente: ${r.patientName ?? r.patientId ?? "-"}'),
                        Text('Cantidad: ${r.quantity}'),
                        Text('Almacén: ${r.warehouseId}'),
                        Text('Fecha: ${r.dispensedAt.toLocal().toIso8601String().split('T').first}'),
                      ],
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Dispensación')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            _buildFilters(),
            const SizedBox(height: 12),
            Expanded(child: _buildList()),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _loadRecords,
        child: const Icon(Icons.refresh),
        tooltip: 'Actualizar',
      ),
    );
  }

  @override
  void dispose() {
    _patientCtrl.dispose();
    super.dispose();
  }
}
