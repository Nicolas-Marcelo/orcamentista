import 'package:flutter/material.dart';
import 'package:orcamentista/services/preference_services.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _limitController = TextEditingController();
  String _selectedCurrency = "R\$";

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await PreferencesService.loadPreferences();
    setState(() {
      _selectedCurrency = prefs['currency'];
      _limitController.text = prefs['limit'].toString();
    });
  }

  Future<void> _savePrefs() async {
    final limit = double.tryParse(_limitController.text) ?? 100.0;
    await PreferencesService.savePreferences(_selectedCurrency, limit);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Configurações salvas!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Configurações")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<String>(
              value: _selectedCurrency,
              items: const [
                DropdownMenuItem(value: "R\$", child: Text("Reais (R\$)")),
                DropdownMenuItem(value: "\$", child: Text("Dólares (\$)")),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedCurrency = value!;
                });
              },
              decoration: const InputDecoration(labelText: "Moeda"),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _limitController,
              decoration: const InputDecoration(labelText: "Limite diário"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _savePrefs,
              child: const Text("Salvar"),
            )
          ],
        ),
      ),
    );
  }
}
