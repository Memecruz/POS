import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDb {
  static Database? _db;

  static Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'frozen_meat_pos.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    // Users / session
    await db.execute('''
      CREATE TABLE session (
        id INTEGER PRIMARY KEY,
        user_id INTEGER,
        name TEXT,
        role TEXT,
        token TEXT
      )
    ''');

    // Today's route
    await db.execute('''
      CREATE TABLE routes (
        id INTEGER PRIMARY KEY,
        name TEXT,
        date TEXT,
        status TEXT
      )
    ''');

    // Customers in route
    await db.execute('''
      CREATE TABLE route_customers (
        id INTEGER PRIMARY KEY,
        route_id INTEGER,
        customer_id INTEGER,
        customer_name TEXT,
        balance REAL,
        sort_order INTEGER
      )
    ''');

    // Orders
    await db.execute('''
      CREATE TABLE orders (
        id INTEGER PRIMARY KEY,
        route_id INTEGER,
        customer_id INTEGER,
        status TEXT,
        total_amount REAL,
        synced INTEGER DEFAULT 1
      )
    ''');

    // Order items
    await db.execute('''
      CREATE TABLE order_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER,
        product_id INTEGER,
        product_name TEXT,
        price_per_kg REAL,
        weights TEXT,
        total_weight REAL,
        subtotal REAL,
        synced INTEGER DEFAULT 0
      )
    ''');

    // Customer prices
    await db.execute('''
      CREATE TABLE customer_prices (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER,
        product_id INTEGER,
        product_name TEXT,
        category TEXT,
        price_per_kg REAL
      )
    ''');

    // Payments (offline queue)
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_id INTEGER,
        customer_id INTEGER,
        amount_paid REAL,
        payment_method TEXT,
        balance_before REAL,
        balance_after REAL,
        receipt_number TEXT,
        paid_at TEXT,
        synced INTEGER DEFAULT 0
      )
    ''');
  }
}