import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Interfaces
import 'domain/repositories/dispense_repository.dart';
import 'domain/repositories/stock_repository.dart';
import 'domain/repositories/medication_repository.dart';

/// Implementaciones
import 'data/repositories/dispense_repository_impl.dart';
import 'data/repositories/stock_repository_impl.dart';
import 'data/repositories/medication_repository_impl.dart';

/// Helpers
import 'data/local/database_helper.dart';

/// Usecases
import 'domain/usecases/save_dispense_record.dart';
import 'domain/usecases/decrement_stock_for_dispense.dart';

/// Bloc
import 'presentation/bloc/dispense_bloc.dart';
import 'presentation/bloc/medication_bloc.dart';
import 'presentation/bloc/batch_bloc.dart';

/// Pages principales
import 'presentation/pages/medication_list_page.dart';
import 'presentation/pages/batch_list_page.dart';
import 'presentation/pages/dispense_page.dart';
import 'presentation/pages/reports_page.dart';

/// Extras desde Drawer
import 'presentation/pages/dispense_history_page.dart';
import 'presentation/pages/medication_form_page.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // --- Helper (única instancia de base de datos) ---
  getIt.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper());

  // --- Repositorios ---
  getIt.registerLazySingleton<DispenseRepository>(() => DispenseRepositoryImpl());
  getIt.registerLazySingleton<StockRepository>(() => StockRepositoryImpl());
  getIt.registerLazySingleton<MedicationRepository>(
        () => MedicationRepositoryImpl(databaseHelper: getIt<DatabaseHelper>()),
  );

  // --- Usecases ---
  getIt.registerLazySingleton<SaveDispenseRecord>(
        () => SaveDispenseRecord(getIt<DispenseRepository>()),
  );

  getIt.registerLazySingleton<DecrementStockForDispense>(
        () => DecrementStockForDispense(
      getIt<StockRepository>(),
      getIt<MedicationRepository>(),
    ),
  );

  // --- BLoCs ---
  getIt.registerFactory<DispenseBloc>(
        () => DispenseBloc(
      saveDispenseRecord: getIt<SaveDispenseRecord>(),
      decrementStock: getIt<DecrementStockForDispense>(),
    ),
  );

  getIt.registerFactory<MedicationBloc>(
        () => MedicationBloc(getIt<MedicationRepository>()),
  );

  getIt.registerFactory<BatchBloc>(
        () => BatchBloc(stockRepository: getIt<StockRepository>()),
  );
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // --- Configuración para escritorio ---
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  setupDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DispenseBloc>(create: (_) => getIt<DispenseBloc>()),
        BlocProvider<MedicationBloc>(create: (_) => getIt<MedicationBloc>()),
        BlocProvider<BatchBloc>(create: (_) => getIt<BatchBloc>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Gestor Inventario Clínico',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: const MainNavigation(),
      ),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const MedicationListPage(),
    const BatchListPage(),
    const DispensePage(),
    ReportsPage(),
  ];

  final List<String> _titles = const [
    "Medicamentos",
    "Lotes",
    "Dispensación",
    "Reportes",
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_currentIndex])),
      body: _pages[_currentIndex],

      // --- Drawer lateral ---
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'Menú de navegación',
                style: TextStyle(color: Colors.white, fontSize: 20),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.add_circle_outline),
              title: const Text("Agregar Medicamento"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MedicationFormPage()),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text("Historial de Dispensación"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DispenseHistoryPage()),
                );
              },
            ),
          ],
        ),
      ),

      // --- Bottom Navigation ---
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.medication),
            label: "Medicamentos",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory),
            label: "Lotes",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_hospital),
            label: "Dispensar",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Reportes",
          ),
        ],
      ),
    );
  }
}
