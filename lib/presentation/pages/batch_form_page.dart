// lib/presentation/pages/batches/batch_form_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/medication_batch.dart';
import '../../domain/entities/medication.dart';
import '../../domain/repositories/stock_repository.dart';
import '../../presentation/bloc/medication_bloc.dart';
import '../../presentation/bloc/medication_event.dart';
import '../../presentation/bloc/medication_state.dart';

class BatchFormPage extends StatefulWidget {
  final MedicationBatch? batch;
  final Medication? medication; // preseleccion opcional

  const BatchFormPage({Key? key, this.batch, this.medication}) : super(key: key);

  @override
  State<BatchFormPage> createState() => _BatchFormPageState();
}

class _BatchFormPageState extends State<BatchFormPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _lotCtrl = TextEditingController();
  DateTime? _expiry;
  final TextEditingController _priceCtrl = TextEditingController(text: '0.0');
  final TextEditingController _qtyCtrl = TextEditingController(text: '0');
  Medication? _selectedMedication;
  final TextEditingController _warehouseCtrl = TextEditingController(text: 'wh_main');

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedMedication = widget.medication;
    if (widget.batch != null) {
      _lotCtrl.text = widget.batch!.lotNumber;
      _expiry = widget.batch!.expiryDate;
      _priceCtrl.text = widget.batch!.purchasePrice.toString();
      _qtyCtrl.text = widget.batch!.quantity.toString();
    }

    // if medication not provided, try to pick first from bloc
    if (_selectedMedication == null) {
      final state = context.read<MedicationBloc>().state;
      if (state is MedicationLoaded && state.medications.isNotEmpty) {
        _selectedMedication = state.medications.first;
      } else {
        try {
          context.read<MedicationBloc>().add(LoadMedicationsEvent());
        } catch (_) {}
      }
    }
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiry ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) setState(() => _expiry = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedMedication == null) {
      _showSnack('Selecciona un medicamento');
      return;
    }

    setState(() => _saving = true);

    final batch = MedicationBatch(
      id: widget.batch?.id ?? '',
      medicationId: _selectedMedication!.id!,
      lotNumber: _lotCtrl.text.trim(),
      expiryDate: _expiry,
      purchasePrice: double.tryParse(_priceCtrl.text.trim()) ?? 0.0,
      quantity: int.tryParse(_qtyCtrl.text.trim()) ?? 0,
    );

    try {
      final repo = context.read<StockRepository>();
      if (widget.batch == null) {
        await repo.createBatch(batch);
        _showSnack('Lote creado');
      } else {
        await repo.updateBatch(batch);
        _showSnack('Lote actualizado');
      }

      Navigator.pop(context, true);
    } catch (e) {
      _showSnack('Error al guardar: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.batch == null ? 'Crear Lote' : 'Editar Lote')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Medication selector
              BlocBuilder<MedicationBloc, MedicationState>(builder: (context, state) {
                if (state is MedicationLoading) return const LinearProgressIndicator();
                if (state is MedicationLoaded) {
                  return DropdownButtonFormField<Medication>(
                    value: _selectedMedication,
                    items: state.medications
                        .map((m) => DropdownMenuItem(value: m, child: Text('${m.name} — ${m.code}')))
                        .toList(),
                    onChanged: (m) => setState(() => _selectedMedication = m),
                    decoration: const InputDecoration(labelText: 'Medicamento', border: OutlineInputBorder()),
                    validator: (_) => _selectedMedication == null ? 'Requerido' : null,
                  );
                }
                return const SizedBox.shrink();
              }),

              const SizedBox(height: 12),

              TextFormField(
                controller: _lotCtrl,
                decoration: const InputDecoration(labelText: 'Número de lote', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9\.]'))],
                      decoration: const InputDecoration(labelText: 'Precio de compra', border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Cantidad inicial', border: OutlineInputBorder()),
                      validator: (v) {
                        final n = int.tryParse(v ?? '0') ?? 0;
                        if (n < 0) return 'No negativo';
                        return null;
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Fecha de vencimiento: ${_expiry != null ? _expiry!.toLocal().toIso8601String().split('T').first : '-'}'),
                trailing: IconButton(icon: const Icon(Icons.calendar_today), onPressed: _pickExpiry),
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _warehouseCtrl,
                decoration: const InputDecoration(labelText: 'Almacén (warehouse id)', border: OutlineInputBorder()),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
                label: Text(_saving ? 'Guardando...' : (widget.batch == null ? 'Crear lote' : 'Actualizar lote')),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _lotCtrl.dispose();
    _priceCtrl.dispose();
    _qtyCtrl.dispose();
    _warehouseCtrl.dispose();
    super.dispose();
  }
}
