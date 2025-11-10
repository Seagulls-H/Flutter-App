import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB('mhike.db');
    return _db!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE hikes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        location TEXT NOT NULL,
        date TEXT NOT NULL,
        has_parking INTEGER NOT NULL,
        length_km REAL NOT NULL,
        difficulty TEXT NOT NULL,
        description TEXT,
        weather TEXT,
        group_size INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE observations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hike_id INTEGER NOT NULL,
        content TEXT NOT NULL,
        time TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (hike_id) REFERENCES hikes (id) ON DELETE CASCADE
      )
    ''');
  }
}
