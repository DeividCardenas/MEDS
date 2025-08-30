import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/medication.dart';
import '../../presentation/bloc/medication_bloc.dart';
import '../../presentation/bloc/medication_event.dart';
import 'medication_form_page.dart';

class MedicationDetailPage extends StatelessWidget {
  final Medication medication;

  const MedicationDetailPage({Key? key, required this.medication}) : super(key: key);

  void _navigateToEdit(BuildContext context) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MedicationFormPage(medication: medication),
      ),
    );
    if (result == true) {
      // Recargar lista después de editar
      context.read<MedicationBloc>().add(LoadMedicationsEvent());
      Navigator.pop(context, true); // Volver también a la lista
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Seguro de eliminar "${medication.name}"?'),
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

    if (confirmed == true) {
      context.read<MedicationBloc>().add(DeleteMedicationEvent(medication.id!));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Medicamento eliminado correctamente'), backgroundColor: Colors.red),
      );
      Navigator.pop(context, true); // Regresar a la lista
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12),
      child: Row(
        children: [
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Medicamento'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: Colors.white),
            onPressed: () => _navigateToEdit(context),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.white),
            onPressed: () => _confirmDelete(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Código', medication.code),
                _buildInfoRow('Nombre', medication.name),
                _buildInfoRow('Ingrediente Activo', medication.activeIngredient),
                _buildInfoRow('Unidad', medication.unit),
                _buildInfoRow('Categoría', medication.category),
                _buildInfoRow('Stock', medication.stock.toString()),
                _buildInfoRow('Número de Lote', medication.batchNumber),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
