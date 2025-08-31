import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:orcamentista/models/expanse.dart';

class DBHelper {
  // Singleton
  static final DBHelper instance = DBHelper._init();
  static Database? _db;

  DBHelper._init();

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB('expenses.db');
    return _db!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        description TEXT,
        value REAL,
        date TEXT
      )
    ''');
  }

  /// adiciona despesa
  Future<int> addExpense(Expense e) async {
    final db = await database;
    return await db.insert('expenses', e.toMap());
  }

  /// lista despesas
  Future<List<Expense>> getExpenses() async {
    final db = await database;
    final res = await db.query('expenses', orderBy: 'id DESC');
    return res.map((m) => Expense.fromMap(m)).toList();
  }
}
