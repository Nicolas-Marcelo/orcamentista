import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService {
  static Future<void> savePreferences(String currency, double limit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', currency);
    await prefs.setDouble('limit', limit);
  }

  static Future<Map<String, dynamic>> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'currency': prefs.getString('currency') ?? 'R\$',
      'limit': prefs.getDouble('limit') ?? 100.0,
    };
  }
}
