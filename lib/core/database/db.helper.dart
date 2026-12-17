import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // 1. Patrón Singleton: Asegura que solo exista UNA instancia de la base de datos 
  // en toda la app para evitar fugas de memoria y bloqueos (locks).
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Constructor privado
  DatabaseHelper._init();

  // 2. Getter asíncrono para acceder a la base de datos
  Future<Database> get database async {
    // Si ya está abierta, la devuelve. Si no, la inicializa.
    if (_database != null) return _database!;
    _database = await _initDB('survival_app.db');
    return _database!;
  }

  // 3. Inicialización física del archivo en el dispositivo
  Future<Database> _initDB(String filePath) async {
    // Obtiene la ruta segura donde iOS/Android permiten guardar bases de datos
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Abre la base de datos y define su versión
    return await openDatabase(
      path,
      version: 1, // Si en el futuro cambiáis las tablas, se sube a 2.
      onCreate: _createDB,
    );
  }

  // 4. Creación de las tablas (Esquema Relacional)
  Future _createDB(Database db, int version) async {
    // Tabla para el Módulo 4: Gestor de Inventario (Pablo)
    // NOTA: SQLite no tiene tipo DATETIME nativo, usamos TEXT para fechas ISO8601.
    await db.execute('''
      CREATE TABLE inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        expiration_date TEXT, 
        category TEXT NOT NULL
      )
    ''');

    // Tabla para el Módulo 1: Wiki de Supervivencia (Álex)
    // NOTA: SQLite no tiene tipo BOOLEAN nativo. Usamos INTEGER (0 = false, 1 = true).
    await db.execute('''
      CREATE TABLE wiki_articles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        category TEXT NOT NULL,
        is_favorite INTEGER NOT NULL DEFAULT 0 
      )
    ''');

    // Aquí en el futuro podéis añadir más tablas si el Sensor Hub o la Baliza SOS 
    // necesitan guardar un historial (ej: 'sos_logs').
  }

  // 5. Cierre seguro de la base de datos
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}