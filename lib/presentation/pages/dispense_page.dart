// lib/presentation/pages/dispense/dispense_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/medication.dart';
import '../../domain/entities/dispense_record.dart';
import '../../presentation/bloc/medication_bloc.dart';
import '../../presentation/bloc/medication_event.dart';
import '../../presentation/bloc/medication_state.dart';
import '../../presentation/bloc/dispense_bloc.dart';
import '../../presentation/bloc/dispense_event.dart';
import '../../presentation/bloc/dispense_state.dart';

class DispensePage extends StatefulWidget {
  const DispensePage({Key? key}) : super(key: key);

  @override
  State<DispensePage> createState() => _DispensePageState();
}

class _DispensePageState extends State<DispensePage> {
  final _formKey = GlobalKey<FormState>();

  Medication? _selectedMedication;
  final TextEditingController _medSearchCtrl = TextEditingController();

  // Patient (simple free-text fallback)
  final TextEditingController _patientCtrl = TextEditingController();

  // Quantity
  final TextEditingController _qtyCtrl = TextEditingController(text: '1');

  // Warehouse id (simple string, adapt if you manage warehouses)
  final TextEditingController _warehouseCtrl = TextEditingController(text: 'main_warehouse');

  // UI helpers
  List<Medication> _medications = [];
  List<Medication> _filteredMeds = [];

  @override
  void initState() {
    super.initState();
    // trigger load medications (your MedicationBloc handles this in list page as well)
    try {
      context.read<MedicationBloc>().add(LoadMedicationsEvent());
    } catch (_) {}

    _medSearchCtrl.addListener(_filterMeds);
  }

  void _filterMeds() {
    final q = _medSearchCtrl.text.toLowerCase();
    setState(() {
      _filteredMeds = _medications
          .where((m) => m.name.toLowerCase().contains(q) || m.code.toLowerCase().contains(q))
          .toList();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (qty <= 0) {
      _showSnack('Cantidad inválida');
      return;
    }

    if (_selectedMedication == null) {
      _showSnack('Selecciona un medicamento');
      return;
    }

    final record = DispenseRecord(
      id: null,
      medicationId: _selectedMedication!.id!,
      batchNumber: null,
      patientId: null,
      patientName: _patientCtrl.text.trim().isEmpty ? null : _patientCtrl.text.trim(),
      quantity: qty,
      warehouseId: _warehouseCtrl.text.trim().isEmpty ? 'main_warehouse' : _warehouseCtrl.text.trim(),
      dispensedAt: DateTime.now(),
    );

    try {
      context.read<DispenseBloc>().add(SaveDispenseEvent(record));
    } catch (e) {
      _showSnack('No hay DispenseBloc disponible: ${e.toString()}');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Dispensación')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    const Text('Selecciona medicamento', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    // Search + dropdown built from MedicationBloc
                    BlocConsumer<MedicationBloc, MedicationState>(
                      listener: (context, state) {
                        if (state is MedicationLoaded) {
                          _medications = List.from(state.medications);
                          _filteredMeds = List.from(_medications);
                        }
                      },
                      builder: (context, state) {
                        if (state is MedicationLoading) return const LinearProgressIndicator();
                        if (state is MedicationLoaded) {
                          return Column(
                            children: [
                              TextFormField(
                                controller: _medSearchCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Buscar medicamento por nombre o código',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.search),
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<Medication>(
                                value: _selectedMedication,
                                items: _filteredMeds
                                    .map((m) => DropdownMenuItem(
                                  value: m,
                                  child: Text('${m.name} — ${m.code} (stock: ${m.stock})'),
                                ))
                                    .toList(),
                                onChanged: (m) => setState(() => _selectedMedication = m),
                                decoration: const InputDecoration(border: OutlineInputBorder()),
                                validator: (_) => _selectedMedication == null ? 'Requerido' : null,
                              ),
                            ],
                          );
                        }

                        // default fallback
                        return const Text('No hay medicamentos cargados');
                      },
                    ),

                    const SizedBox(height: 12),

                    // Patient
                    TextFormField(
                      controller: _patientCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Paciente (nombre o documento)',
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Quantity
                    TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Cantidad a dispensar', border: OutlineInputBorder()),
                      validator: (v) {
                        final n = int.tryParse(v ?? '0') ?? 0;
                        if (n <= 0) return 'Cantidad debe ser mayor que 0';
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    // Warehouse
                    TextFormField(
                      controller: _warehouseCtrl,
                      decoration: const InputDecoration(labelText: 'Almacén (warehouse id)', border: OutlineInputBorder()),
                    ),

                    const SizedBox(height: 20),

                    // Submit button wrapped with DispenseBloc consumer
                    BlocConsumer<DispenseBloc, DispenseState>(
                      listener: (context, state) {
                        if (state is DispenseSuccess) {
                          _showSnack('Dispensación registrada');
                          // reset form
                          setState(() {
                            _selectedMedication = null;
                            _medSearchCtrl.clear();
                            _patientCtrl.clear();
                            _qtyCtrl.text = '1';
                          });
                        } else if (state is DispenseError) {
                          _showSnack('Error: ${state.message}');
                        }
                      },
                      builder: (context, state) {
                        final loading = state is DispenseLoading;
                        return ElevatedButton.icon(
                          onPressed: loading ? null : _submit,
                          icon: loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
                          label: Text(loading ? 'Registrando...' : 'Registrar entrega'),
                          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // Helpful tips / link to history
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton.icon(
                          onPressed: () => Navigator.pushNamed(context, '/dispense_history'),
                          icon: const Icon(Icons.history),
                          label: const Text('Ver historial'),
                        ),
                        TextButton.icon(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                          label: const Text('Cerrar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _medSearchCtrl.dispose();
    _patientCtrl.dispose();
    _qtyCtrl.dispose();
    _warehouseCtrl.dispose();
    super.dispose();
  }
}
