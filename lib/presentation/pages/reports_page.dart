import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../data/local/database_helper.dart';

class ReportsPage extends StatefulWidget {
  @override
  _ReportsPageState createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage>
    with SingleTickerProviderStateMixin {
  final dbHelper = DatabaseHelper();

  late TabController _tabController;

  // Datos para consumo por periodo
  DateTimeRange? _selectedRange;
  List<Map<String, dynamic>> _consumptionData = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _pickDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: _selectedRange ??
          DateTimeRange(
            start: DateTime.now().subtract(Duration(days: 30)),
            end: DateTime.now(),
          ),
    );

    if (picked != null) {
      setState(() {
        _selectedRange = picked;
      });
      await _loadConsumption();
    }
  }

  Future<void> _loadConsumption() async {
    if (_selectedRange == null) return;
    final start = DateFormat('yyyy-MM-dd').format(_selectedRange!.start);
    final end = DateFormat('yyyy-MM-dd').format(_selectedRange!.end);

    final data = await dbHelper.getConsumptionByPeriod(start, end);
    setState(() {
      _consumptionData = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("📊 Reportes"),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: "Stock actual"),
            Tab(text: "Próx. a vencer"),
            Tab(text: "Consumo"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildStockTab(),
          _buildExpiringTab(),
          _buildConsumptionTab(),
        ],
      ),
    );
  }

  /// TAB 1: Stock actual
  Widget _buildStockTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: dbHelper.getStockSummary(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        final data = snapshot.data!;
        if (data.isEmpty) return Center(child: Text("Sin datos de stock"));

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final med = data[index];
            return ListTile(
              leading: Icon(Icons.medication, color: Colors.blue),
              title: Text(med['medication_name'] ?? "Medicamento"),
              trailing: Text(
                "${med['total_stock']}",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            );
          },
        );
      },
    );
  }

  /// TAB 2: Próximos a vencer
  Widget _buildExpiringTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: dbHelper.getExpiringBatches(30),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        final data = snapshot.data!;
        if (data.isEmpty) return Center(child: Text("No hay lotes próximos a vencer"));

        return ListView.builder(
          itemCount: data.length,
          itemBuilder: (context, index) {
            final batch = data[index];
            return Card(
              margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: Icon(Icons.warning, color: Colors.redAccent),
                title: Text("${batch['medication_name']} (Lote ${batch['lot_number']})"),
                subtitle: Text("Vence: ${batch['expiry_date']}"),
                trailing: Text(
                  "${batch['stock_qty'] ?? 0}",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// TAB 3: Consumo por periodo
  Widget _buildConsumptionTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: ElevatedButton.icon(
            onPressed: _pickDateRange,
            icon: Icon(Icons.date_range),
            label: Text("Seleccionar rango de fechas"),
          ),
        ),
        if (_selectedRange != null)
          Text(
            "Del ${DateFormat('dd/MM/yyyy').format(_selectedRange!.start)} "
                "al ${DateFormat('dd/MM/yyyy').format(_selectedRange!.end)}",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        Expanded(
          child: _consumptionData.isEmpty
              ? Center(child: Text("Selecciona un rango de fechas"))
              : ListView.builder(
            itemCount: _consumptionData.length,
            itemBuilder: (context, index) {
              final row = _consumptionData[index];
              return ListTile(
                leading: Icon(Icons.local_hospital, color: Colors.green),
                title: Text(row['medication_name'] ?? "Medicamento"),
                trailing: Text(
                  "${row['total_dispensed']}",
                  style:
                  TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
