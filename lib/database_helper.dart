import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'product_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('inventory_app.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE ProductTable (
      BarcodeNo TEXT PRIMARY KEY,
      ProductName TEXT NOT NULL,
      Category TEXT NOT NULL,
      UnitPrice REAL NOT NULL,
      TaxRate INTEGER NOT NULL,
      Price REAL NOT NULL,
      StockInfo INTEGER
    )
    ''');
  }

  // Yeni ürün ekle
  Future<int> createProduct(Product product) async {
    final db = await instance.database;
    return await db.insert('ProductTable', product.toMap());
  }

  // Tüm ürünleri getir
  Future<List<Product>> getAllProducts() async {
    final db = await instance.database;
    final result = await db.query('ProductTable');
    return result.map((json) => Product.fromMap(json)).toList();
  }

  // Tek bir ürün ara (Barkoda göre)
  Future<Product?> getProductByBarcode(String barcode) async {
    final db = await instance.database;
    final result = await db.query(
      'ProductTable',
      where: 'BarcodeNo = ?',
      whereArgs: [barcode],
    );

    if (result.isNotEmpty) {
      return Product.fromMap(result.first);
    } else {
      return null;
    }
  }

  // Güncelle
  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return db.update(
      'ProductTable',
      product.toMap(),
      where: 'BarcodeNo = ?',
      whereArgs: [product.barcodeNo],
    );
  }

  // Sil
  Future<int> deleteProduct(String barcode) async {
    final db = await instance.database;
    return await db.delete(
      'ProductTable',
      where: 'BarcodeNo = ?',
      whereArgs: [barcode],
    );
  }
}