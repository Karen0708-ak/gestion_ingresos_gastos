import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseConnection {
  // Singleton para manejar la conexión
  static final DatabaseConnection instance = DatabaseConnection._internal();
  factory DatabaseConnection() => instance;
  DatabaseConnection._internal();

  static Database? _database;

  Future<Database> get db async {
    if (_database != null) return _database!;
    _database = await _initializeDb();
    return _database!;
  }

  Future<Database> _initializeDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'finanzas.db'); // Base de datos local

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        // Tabla de categorías
        await db.execute('''
          CREATE TABLE categorias(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            tipo TEXT NOT NULL, -- ingreso o gasto
            color TEXT
          )
        ''');

        // Tabla de transacciones
        await db.execute('''
          CREATE TABLE transacciones(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            monto REAL NOT NULL,
            tipo TEXT NOT NULL, -- ingreso o gasto
            categoria_id INTEGER,
            fecha TEXT NOT NULL,
            descripcion TEXT,
            FOREIGN KEY (categoria_id) REFERENCES categorias(id)
          )
        ''');

        // Tabla de ajustes opcional
        await db.execute('''
          CREATE TABLE ajustes(
            id INTEGER PRIMARY KEY,
            moneda TEXT,
            notificaciones INTEGER
          )
        ''');
      },
    );
  }
}
