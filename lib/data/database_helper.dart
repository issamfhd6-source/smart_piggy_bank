import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/debt_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'smart_piggy_bank.db');
    return await openDatabase(
      path,
      version: 7, // رفعنا النسخة لـ 7
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 7) {
          await db.execute('''CREATE TABLE debts (id INTEGER PRIMARY KEY AUTOINCREMENT, person_name TEXT NOT NULL, amount REAL NOT NULL, paid_amount REAL DEFAULT 0, type TEXT NOT NULL, category_id INTEGER, date TEXT NOT NULL, notes TEXT)''');
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''CREATE TABLE categories (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, currency TEXT NOT NULL, profit_type TEXT NOT NULL, unit_name TEXT, profit_value REAL NOT NULL, amount_base REAL DEFAULT 1000, total_profit REAL DEFAULT 0)''');
    await db.execute('''CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, category_id INTEGER NOT NULL, type TEXT NOT NULL, amount REAL NOT NULL, paid_amount REAL DEFAULT 0, quantity REAL DEFAULT 0, currency TEXT NOT NULL, date TEXT NOT NULL, note TEXT, priority TEXT DEFAULT "عادية", person_name TEXT DEFAULT "", payment_status TEXT DEFAULT "نقدي")''');
    await db.execute('''CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)''');
    await db.execute('''CREATE TABLE debts (id INTEGER PRIMARY KEY AUTOINCREMENT, person_name TEXT NOT NULL, amount REAL NOT NULL, paid_amount REAL DEFAULT 0, type TEXT NOT NULL, category_id INTEGER, date TEXT NOT NULL, notes TEXT)''');
  }

  // --- دوال الديون ---
  Future<int> insertDebt(DebtModel debt) async { final db = await database; return await db.insert('debts', debt.toMap()); }
  Future<int> updateDebt(DebtModel debt) async { final db = await database; return await db.update('debts', debt.toMap(), where: 'id = ?', whereArgs: [debt.id]); }
  Future<List<DebtModel>> getDebts() async { final db = await database; final maps = await db.query('debts', orderBy: 'date DESC'); return List.generate(maps.length, (i) => DebtModel.fromMap(maps[i])); }
  Future<void> deleteDebt(int id) async { final db = await database; await db.delete('debts', where: 'id = ?', whereArgs: [id]); }

  // --- دوال الأصناف والعمليات (نفسها) ---
  Future<int> insertCategory(CategoryModel category) async { final db = await database; return await db.insert('categories', category.toMap()); }
  Future<int> updateCategory(CategoryModel category) async { final db = await database; return await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]); }
  Future<List<CategoryModel>> getCategories() async { final db = await database; final maps = await db.query('categories'); return List.generate(maps.length, (i) => CategoryModel.fromMap(maps[i])); }
  Future<void> deleteCategory(int id) async { final db = await database; await db.delete('transactions', where: 'category_id = ?', whereArgs: [id]); await db.delete('categories', where: 'id = ?', whereArgs: [id]); }

  Future<int> insertTransaction(TransactionModel transaction) async { final db = await database; return await db.insert('transactions', transaction.toMap()); }
  Future<int> updateTransaction(TransactionModel transaction) async { final db = await database; return await db.update('transactions', transaction.toMap(), where: 'id = ?', whereArgs: [transaction.id]); }
  Future<List<TransactionModel>> getTransactions() async { final db = await database; final maps = await db.query('transactions', orderBy: 'date DESC'); return List.generate(maps.length, (i) => TransactionModel.fromMap(maps[i])); }
  Future<void> deleteTransaction(int id) async { final db = await database; await db.delete('transactions', where: 'id = ?', whereArgs: [id]); }

  // --- دوال الإعدادات ---
  Future<void> saveSetting(String key, String value) async { final db = await database; await db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<String?> getSetting(String key) async { final db = await database; final maps = await db.query('settings', where: 'key = ?', whereArgs: [key]); if (maps.isNotEmpty) return maps.first['value'] as String; return null; }
  Future<void> clearAllData() async { final db = await database; await db.delete('transactions'); await db.delete('categories'); await db.delete('debts'); }
  Future<void> insertCategoryWithId(CategoryModel category) async { final db = await database; await db.insert('categories', category.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<void> insertTransactionWithId(TransactionModel transaction) async { final db = await database; await db.insert('transactions', transaction.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
}
