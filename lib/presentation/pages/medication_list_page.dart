import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/medication.dart';
import '../../presentation/bloc/medication_bloc.dart';
import '../../presentation/bloc/medication_event.dart';
import '../../presentation/bloc/medication_state.dart';
import 'medication_form_page.dart';

enum SortOption { name, stock }

class MedicationListPage extends StatefulWidget {
  const MedicationListPage({Key? key}) : super(key: key);

  @override
  State<MedicationListPage> createState() => _MedicationListPageState();
}

class _MedicationListPageState extends State<MedicationListPage> {
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  SortOption _sortOption = SortOption.name;
  List<Medication> _medications = [];
  List<Medication> _filteredMeds = [];

  @override
  void initState() {
    super.initState();
    context.read<MedicationBloc>().add(LoadMedicationsEvent());
    _searchController.addListener(_filterMedications);
  }

  void _filterMedications() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMeds = _medications
          .where((med) =>
      med.name.toLowerCase().contains(query) ||
          med.code.toLowerCase().contains(query))
          .toList();
    });
  }

  void _sortMedications() {
    setState(() {
      if (_sortOption == SortOption.name) {
        _filteredMeds.sort((a, b) => a.name.compareTo(b.name));
      } else {
        _filteredMeds.sort((a, b) => b.stock.compareTo(a.stock));
      }
    });
  }

  Future<void> _navigateToForm([Medication? med]) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MedicationFormPage(medication: med),
      ),
    );
    if (result == true) {
      context.read<MedicationBloc>().add(LoadMedicationsEvent());
    }
  }

  Future<void> _confirmDelete(Medication med) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Seguro de eliminar "${med.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      context.read<MedicationBloc>().add(DeleteMedicationEvent(med.id!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Medicamentos'),
        actions: [
          PopupMenuButton<SortOption>(
            icon: const Icon(Icons.sort),
            onSelected: (option) {
              setState(() => _sortOption = option);
              _sortMedications();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: SortOption.name, child: Text('Ordenar por nombre')),
              PopupMenuItem(value: SortOption.stock, child: Text('Ordenar por stock')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o código',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: BlocConsumer<MedicationBloc, MedicationState>(
              listener: (context, state) {
                if (state is MedicationError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(state.message), backgroundColor: Colors.red),
                  );
                } else if (state is MedicationLoaded) {
                  _medications = List.from(state.medications);
                  _filteredMeds = List.from(_medications);
                  _sortMedications();
                }
              },
              builder: (context, state) {
                if (state is MedicationLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (_filteredMeds.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => context.read<MedicationBloc>().add(LoadMedicationsEvent()),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('No hay medicamentos disponibles.')),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => context.read<MedicationBloc>().add(LoadMedicationsEvent()),
                  child: ListView.builder(
                    key: _listKey,
                    itemCount: _filteredMeds.length,
                    itemBuilder: (context, index) {
                      final med = _filteredMeds[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        elevation: 2,
                        child: ListTile(
                          title: Text(med.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text('Código: ${med.code} | Stock: ${med.stock}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _navigateToForm(med),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _confirmDelete(med),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        child: const Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
