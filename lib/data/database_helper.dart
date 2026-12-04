import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../models/product_model.dart';
import '../models/invoice_model.dart';
import '../models/invoice_item_model.dart';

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
      version: 5, // تم رفع النسخة
      onCreate: _onCreate,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 4) {
          // (تجاهلنا 2 و 3 لأننا بنيناها سابقاً)
          await db.execute('ALTER TABLE transactions ADD COLUMN person_name TEXT DEFAULT ""');
          await db.execute('ALTER TABLE transactions ADD COLUMN payment_status TEXT DEFAULT "نقدي"');
          await db.execute('ALTER TABLE transactions ADD COLUMN paid_amount REAL DEFAULT 0');
          await db.execute('''CREATE TABLE products (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, barcode TEXT, price REAL NOT NULL, currency TEXT NOT NULL)''');
        }
        if (oldVersion < 5) {
          // ترقية جدول المنتجات للنسخة الجديدة (الحماية والكمية)
          await db.execute('DROP TABLE IF EXISTS products'); // مسح الجدول القديم وتحديثه
          await db.execute('''CREATE TABLE products (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, barcode TEXT, quantity REAL NOT NULL, unit_name TEXT NOT NULL, base_price REAL NOT NULL, base_currency TEXT NOT NULL, purchase_exchange_rate REAL NOT NULL, protected_lira_price REAL NOT NULL)''');
          
          // إنشاء جداول الفواتير
          await db.execute('''CREATE TABLE invoices (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, exchange_rate REAL NOT NULL, total_new_lira REAL NOT NULL, total_old_lira REAL NOT NULL, total_usd REAL NOT NULL, customer_name TEXT)''');
          await db.execute('''CREATE TABLE invoice_items (id INTEGER PRIMARY KEY AUTOINCREMENT, invoice_id INTEGER NOT NULL, product_id INTEGER NOT NULL, product_name TEXT NOT NULL, quantity REAL NOT NULL, unit_price REAL NOT NULL, currency TEXT NOT NULL, total_price REAL NOT NULL, FOREIGN KEY(invoice_id) REFERENCES invoices(id) ON DELETE CASCADE)''');
        }
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''CREATE TABLE categories (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, currency TEXT NOT NULL, profit_type TEXT NOT NULL, unit_name TEXT, profit_value REAL NOT NULL, amount_base REAL DEFAULT 1000, total_profit REAL DEFAULT 0)''');
    await db.execute('''CREATE TABLE transactions (id INTEGER PRIMARY KEY AUTOINCREMENT, category_id INTEGER NOT NULL, type TEXT NOT NULL, amount REAL NOT NULL, paid_amount REAL DEFAULT 0, quantity REAL DEFAULT 0, currency TEXT NOT NULL, date TEXT NOT NULL, note TEXT, priority TEXT DEFAULT "عادية", person_name TEXT DEFAULT "", payment_status TEXT DEFAULT "نقدي")''');
    await db.execute('''CREATE TABLE settings (key TEXT PRIMARY KEY, value TEXT)''');
    
    await db.execute('''CREATE TABLE products (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, barcode TEXT, quantity REAL NOT NULL, unit_name TEXT NOT NULL, base_price REAL NOT NULL, base_currency TEXT NOT NULL, purchase_exchange_rate REAL NOT NULL, protected_lira_price REAL NOT NULL)''');
    await db.execute('''CREATE TABLE invoices (id INTEGER PRIMARY KEY AUTOINCREMENT, date TEXT NOT NULL, exchange_rate REAL NOT NULL, total_new_lira REAL NOT NULL, total_old_lira REAL NOT NULL, total_usd REAL NOT NULL, customer_name TEXT)''');
    await db.execute('''CREATE TABLE invoice_items (id INTEGER PRIMARY KEY AUTOINCREMENT, invoice_id INTEGER NOT NULL, product_id INTEGER NOT NULL, product_name TEXT NOT NULL, quantity REAL NOT NULL, unit_price REAL NOT NULL, currency TEXT NOT NULL, total_price REAL NOT NULL)''');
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

  // --- دوال المنتجات ---
  Future<int> insertProduct(ProductModel product) async { final db = await database; return await db.insert('products', product.toMap()); }
  Future<List<ProductModel>> getProducts() async { final db = await database; final maps = await db.query('products'); return List.generate(maps.length, (i) => ProductModel.fromMap(maps[i])); }
  Future<void> deleteProduct(int id) async { final db = await database; await db.delete('products', where: 'id = ?', whereArgs: [id]); }

  // --- دوال الفواتير ---
  Future<int> insertInvoice(InvoiceModel invoice) async { final db = await database; return await db.insert('invoices', invoice.toMap()); }
  Future<int> insertInvoiceItem(InvoiceItemModel item) async { final db = await database; return await db.insert('invoice_items', item.toMap()); }
  Future<List<InvoiceModel>> getInvoices() async { final db = await database; final maps = await db.query('invoices', orderBy: 'date DESC'); return List.generate(maps.length, (i) => InvoiceModel.fromMap(maps[i])); }
  Future<List<InvoiceItemModel>> getInvoiceItems(int invoiceId) async { final db = await database; final maps = await db.query('invoice_items', where: 'invoice_id = ?', whereArgs: [invoiceId]); return List.generate(maps.length, (i) => InvoiceItemModel.fromMap(maps[i])); }

  // --- دوال الإعدادات والنسخ ---
  Future<void> saveSetting(String key, String value) async { final db = await database; await db.insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<String?> getSetting(String key) async { final db = await database; final maps = await db.query('settings', where: 'key = ?', whereArgs: [key]); if (maps.isNotEmpty) return maps.first['value'] as String; return null; }
  Future<void> clearAllData() async { final db = await database; await db.delete('transactions'); await db.delete('categories'); await db.delete('products'); await db.delete('invoices'); await db.delete('invoice_items'); }
  Future<void> insertCategoryWithId(CategoryModel category) async { final db = await database; await db.insert('categories', category.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
  Future<void> insertTransactionWithId(TransactionModel transaction) async { final db = await database; await db.insert('transactions', transaction.toMap(), conflictAlgorithm: ConflictAlgorithm.replace); }
}
