import 'package:flutter/material.dart';
import 'package:orcamentista/db/db_helper.dart';
import 'package:orcamentista/models/expanse.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _db = DBHelper.instance;
  List<Expense> _expenses = [];

  final _descController = TextEditingController();
  final _valueController = TextEditingController();

  Future<void> _loadExpenses() async {
    final data = await _db.getExpenses();
    setState(() {
      _expenses = data;
    });
  }

Future<void> _addExpense() async {
  final desc = _descController.text.trim();
  final val = double.tryParse(_valueController.text);

  if (desc.isEmpty) {
    print("Descrição vazia, não é possível adicionar.");
    return;
  }

  if (val == null || val <= 0) {
    print("Valor inválido: ${_valueController.text}");
    return;
  }

  final expense = Expense(
    description: desc,
    value: val,
    date: DateTime.now().toIso8601String(),
  );

  try {
    final result = await DBHelper.instance.addExpense(expense);
    print("Despesa adicionada com sucesso: $expense (resultado: $result)");
  } catch (e) {
    print("Erro ao adicionar despesa: $e");
    return;
  }

  _descController.clear();
  _valueController.clear();
  
  await _loadExpenses(); // ou _loadData() dependendo da tela
}

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Despesas")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(child: TextField(controller: _descController, decoration: const InputDecoration(labelText: "Descrição"))),
                Expanded(child: TextField(controller: _valueController, decoration: const InputDecoration(labelText: "Valor"), keyboardType: TextInputType.number)),
                IconButton(onPressed: _addExpense, icon: const Icon(Icons.add)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _expenses.length,
              itemBuilder: (context, index) {
                final exp = _expenses[index];
                return ListTile(
                  title: Text(exp.description),
                  subtitle: Text(exp.date),
                  trailing: Text("R\$ ${exp.value.toStringAsFixed(2)}"),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
