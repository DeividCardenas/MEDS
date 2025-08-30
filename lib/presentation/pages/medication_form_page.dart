import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/medication.dart';
import '../../presentation/bloc/medication_bloc.dart';
import '../../presentation/bloc/medication_event.dart';

class MedicationFormPage extends StatefulWidget {
  final Medication? medication;

  const MedicationFormPage({Key? key, this.medication}) : super(key: key);

  @override
  State<MedicationFormPage> createState() => _MedicationFormPageState();
}

class _MedicationFormPageState extends State<MedicationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController activeIngredientController = TextEditingController();
  final TextEditingController unitController = TextEditingController();
  final TextEditingController categoryController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController batchController = TextEditingController();

  bool _isModified = false;

  @override
  void initState() {
    super.initState();
    if (widget.medication != null) {
      codeController.text = widget.medication!.code;
      nameController.text = widget.medication!.name;
      activeIngredientController.text = widget.medication!.activeIngredient;
      unitController.text = widget.medication!.unit;
      categoryController.text = widget.medication!.category;
      stockController.text = widget.medication!.stock.toString();
      batchController.text = widget.medication!.batchNumber;
    }

    for (var c in [
      codeController,
      nameController,
      activeIngredientController,
      unitController,
      categoryController,
      stockController,
      batchController
    ]) {
      c.addListener(() => setState(() => _isModified = true));
    }
  }

  Future<bool> _onWillPop() async {
    if (!_isModified) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Descartar cambios?'),
        content: const Text('Tienes cambios sin guardar, ¿quieres descartarlos?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Descartar'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red)),
        ],
      ),
    );
    return discard ?? false;
  }

  void _saveMedication() {
    if (_formKey.currentState!.validate()) {
      final newMed = Medication(
        id: widget.medication?.id,
        code: codeController.text.trim(),
        name: nameController.text.trim(),
        activeIngredient: activeIngredientController.text.trim(),
        unit: unitController.text.trim(),
        category: categoryController.text.trim(),
        stock: int.tryParse(stockController.text.trim()) ?? 0,
        batchNumber: batchController.text.trim(),
      );

      final bloc = context.read<MedicationBloc>();

      if (widget.medication == null) {
        bloc.add(AddMedicationEvent(newMed));
      } else {
        bloc.add(UpdateMedicationEvent(newMed));
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.medication == null
              ? 'Medicamento agregado correctamente'
              : 'Medicamento actualizado correctamente'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );

      Navigator.pop(context, true);
    }
  }

  Widget _buildTextField(TextEditingController c, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        child: TextFormField(
            controller: c,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
            ),
          keyboardType: keyboardType,
          validator: (value) {
            if (value == null || value.trim().isEmpty) return 'Requerido';
            return null;
          },
        ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.medication == null ? 'Agregar Medicamento' : 'Editar Medicamento'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                ExpansionTile(
                  title: const Text('Información básica'),
                  initiallyExpanded: true,
                  children: [
                    _buildTextField(codeController, 'Código'),
                    _buildTextField(nameController, 'Nombre'),
                    _buildTextField(activeIngredientController, 'Ingrediente Activo'),
                  ],
                ),
                ExpansionTile(
                  title: const Text('Detalles'),
                  initiallyExpanded: true,
                  children: [
                    _buildTextField(unitController, 'Unidad'),
                    _buildTextField(categoryController, 'Categoría'),
                    _buildTextField(stockController, 'Stock', keyboardType: TextInputType.number),
                    _buildTextField(batchController, 'Número de Lote'),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: _saveMedication,
                  icon: const Icon(Icons.save),
                  label: Text(widget.medication == null ? 'Agregar' : 'Actualizar'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    codeController.dispose();
    nameController.dispose();
    activeIngredientController.dispose();
    unitController.dispose();
    categoryController.dispose();
    stockController.dispose();
    batchController.dispose();
    super.dispose();
  }
}
