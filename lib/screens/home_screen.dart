import 'package:flutter/material.dart';
import 'package:orcamentista/db/db_helper.dart';
import 'package:orcamentista/models/expanse.dart';
import 'package:orcamentista/services/preference_services.dart';
import 'package:orcamentista/screens/settings_screens.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _descController = TextEditingController();
  final _valueController = TextEditingController();

  List<Expense> _expenses = [];
  String _currency = "R\$";
  double _limit = 100.0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

Future<void> _loadData() async {
  final prefs = await PreferencesService.loadPreferences();
  final data = await DBHelper.instance.getExpenses(); // <-- ajustado
  setState(() {
    _currency = prefs['currency'];
    _limit = prefs['limit'];
    _expenses = data;
  });
}

Future<void> _addExpense() async {
  final desc = _descController.text.trim();
  final val = double.tryParse(_valueController.text) ?? 0.0;
  if (desc.isEmpty || val <= 0) return;

  final expense = Expense(
    description: desc,
    value: val,
    date: DateTime.now().toIso8601String(),
  );

  await DBHelper.instance.addExpense(expense);
  _descController.clear();
  _valueController.clear();
  _loadData();
}


  double get _todayTotal {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return _expenses
        .where((e) => e.date.startsWith(today))
        .fold(0.0, (sum, e) => sum + e.value);
  }

  @override
  Widget build(BuildContext context) {
    final overLimit = _todayTotal > _limit;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Controle de Gastos"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
              _loadData();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: "Descrição"),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 100,
                  child: TextField(
                    controller: _valueController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Valor"),
                  ),
                ),
                IconButton(
                  onPressed: _addExpense,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              "Gasto de hoje: $_currency ${_todayTotal.toStringAsFixed(2)} / Limite: $_currency ${_limit.toStringAsFixed(2)}",
              style: TextStyle(
                color: overLimit ? Colors.red : Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            child: _expenses.isEmpty
                ? const Center(child: Text("Nenhuma despesa registrada"))
                : ListView.builder(
                    itemCount: _expenses.length,
                    itemBuilder: (_, i) {
                      final e = _expenses[i];
                      return ListTile(
                        title: Text(e.description),
                        subtitle: Text(e.date),
                        trailing: Text("$_currency ${e.value.toStringAsFixed(2)}"),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }
}
