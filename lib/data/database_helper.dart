import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';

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
    String path = join(await getDatabasesPath(), 'smart_piggy_bank_v9.db'); 
    return await openDatabase(
      path,
      version: 9, 
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // جدول الأصناف (ضفنا savings_percentage)
    await db.execute('''CREATE TABLE categories (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, currency TEXT NOT NULL, profit_type TEXT NOT NULL, unit_name TEXT, profit_value REAL NOT NULL, amount_base REAL DEFAULT 10, savings_percentage REAL DEFAULT 20)''');
    
    // جدول العمليات
    await db.execute('''CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, category_id INTEGER NOT NULL, type TEXT NOT NULL, amount REAL NOT NULL, quantity REAL DEFAULT 0, currency TEXT NOT NULL, date TEXT NOT NULL, note TEXT, priority TEXT DEFAULT "عادية")''');
    
    // جدول الديون (ضفنا category_id)
    await db.execute('''CREATE TABLE debts (id INTEGER PRIMARY KEY AUTOINCREMENT, person_name TEXT NOT NULL, total_amount REAL NOT NULL, type TEXT NOT NULL, currency TEXT NOT NULL, category_id INTEGER DEFAULT -2, date TEXT NOT NULL, notes TEXT)''');
    
    // جدول دفعات الديون
    await db.execute('''CREATE TABLE debt_payments (id INTEGER PRIMARY KEY AUTOINCREMENT, debt_id INTEGER NOT NULL, amount REAL NOT NULL, date TEXT NOT NULL)''');
    
    // جدول الإعدادات
    await db.execute('''CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)''');
  }

  // --- دوال الأصناف ---
  Future<int> insertCategory(CategoryModel category) async { final db = await database; return await db.insert('categories', category.toMap()); }
  Future<int> updateCategory(CategoryModel category) async { final db = await database; return await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]); }
  Future<List<CategoryModel>> getCategories() async { final db = await database; final maps = await db.query('categories'); return List.generate(maps.length, (i) => CategoryModel.fromMap(maps[i])); }
  Future<void> deleteCategory(int id) async { final db = await database; await db.delete('transactions', where: 'category_id = ?', whereArgs: [id]); await db.delete('categories', where: 'id = ?', whereArgs: [id]); }

  // --- دوال العمليات ---
  Future<int> insertTransaction(TransactionModel transaction) async { final db = await database; return await db.insert('transactions', transaction.toMap()); }
  Future<int> updateTransaction(TransactionModel transaction) async { final db = await database; return await db.update('transactions', transaction.toMap(), where: 'id = ?', whereArgs: [transaction.id]); }
  Future<List<TransactionModel>> getTransactions() async { final db = await database; final maps = await db.query('transactions', orderBy: 'date DESC'); return List.generate(maps.length, (i) => TransactionModel.fromMap(maps[i])); }
  Future<void> deleteTransaction(int id) async { final db = await database; await db.delete('transactions', where: 'id = ?', whereArgs: [id]); }

  // --- دوال الديون ---
  Future<int> insertDebt(DebtModel debt) async { final db = await database; return await db.insert('debts', debt.toMap()); }
  Future<List<DebtModel>> getDebts() async { final db = await database; final maps = await db.query('debts', orderBy: 'date DESC'); return List.generate(maps.length, (i) => DebtModel.fromMap(maps[i])); }
  Future<void> deleteDebt(int id) async { final db = await database; await db.delete('debt_payments', where: 'debt_id = ?', whereArgs: [id]); await db.delete('debts', where: 'id = ?', whereArgs: [id]); }

  // --- دوال دفعات الديون ---
  Future<int> insertDebtPayment(DebtPaymentModel payment) async { final db = await database; return await db.insert('debt_payments', payment.toMap()); }
  Future<List<DebtPaymentModel>> getDebtPayments(int debtId) async { final db = await database; final maps = await db.query('debt_payments', where: 'debt_id = ?', whereArgs: [debtId], orderBy: 'date ASC'); return List.generate(maps.length, (i) => DebtPaymentModel.fromMap(maps[i])); }

  // --- دوال الإعدادات والنسخ ---
  Future<void> saveSetting(String key, String value) async { final db = await database; await db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<String?> getSetting(String key) async { final db = await database; final maps = await db.query('settings', where: 'key = ?', whereArgs: [key]); if (maps.isNotEmpty) return maps.first['value'] as String; return null; }
  
  Future<void> clearAllData() async { 
    final db = await database; 
    await db.delete('transactions'); 
    await db.delete('categories'); 
    await db.delete('debt_payments'); 
    await db.delete('debts'); 
  }

  Future<void> insertCategoryWithId(Map<String, dynamic> map) async { final db = await database; await db.insert('categories', map, conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<void> insertTransactionWithId(Map<String, dynamic> map) async { final db = await database; await db.insert('transactions', map, conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<void> insertDebtWithId(Map<String, dynamic> map) async { final db = await database; await db.insert('debts', map, conflictAlgorithm: ConflictAlgorithm.replace); }
}
