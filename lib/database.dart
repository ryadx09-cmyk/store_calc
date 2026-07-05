import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class AppDatabase {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'store_calc.db');
    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE,
        password TEXT,
        role TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name_ar TEXT,
        name_fr TEXT,
        name_en TEXT,
        category TEXT,
        unit TEXT,
        price REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE operations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        client_name TEXT,
        client_phone TEXT,
        width REAL,
        height REAL,
        surface REAL,
        rideau_id INTEGER,
        motor_id INTEGER,
        accessories TEXT,
        worker_days INTEGER,
        daily_rate REAL,
        worker_total REAL,
        transport REAL,
        other_expenses REAL,
        total_price REAL,
        status TEXT DEFAULT 'pending',
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        worker_name TEXT,
        days INTEGER,
        daily_rate REAL,
        total REAL,
        date TEXT
      )
    ''');

    await db.insert('users', {
      'username': 'admin',
      'password': '1234',
      'role': 'admin',
    });
  }

  static Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await database;
    return await db.query('products', orderBy: 'category, name_ar');
  }

  static Future<List<Map<String, dynamic>>> getProductsByCategory(String cat) async {
    final db = await database;
    return await db.query('products', where: 'category = ?', whereArgs: [cat]);
  }

  static Future<int> addProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.insert('products', product);
  }

  static Future<int> updateProduct(int id, Map<String, dynamic> data) async {
    final db = await database;
    return await db.update('products', data, where: 'id = ?', whereArgs: [id]);
  }

  static Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> getOperations() async {
    final db = await database;
    return await db.query('operations', orderBy: 'created_at DESC');
  }

  static Future<int> addOperation(Map<String, dynamic> op) async {
    final db = await database;
    return await db.insert('operations', op);
  }

  static Future<int> updateOperationStatus(int id, String status) async {
    final db = await database;
    return await db.update('operations', {'status': status}, where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> getExpenses() async {
    final db = await database;
    return await db.query('expenses', orderBy: 'date DESC');
  }

  static Future<int> addExpense(Map<String, dynamic> exp) async {
    final db = await database;
    return await db.insert('expenses', exp);
  }
}
