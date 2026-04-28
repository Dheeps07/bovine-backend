import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/prediction.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _db;

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'bovine.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE scans (
            id           INTEGER PRIMARY KEY AUTOINCREMENT,
            animal_type  TEXT,
            origin       TEXT,
            breed        TEXT,
            breed_conf   REAL,
            lsd_result   TEXT,
            lsd_conf     REAL,
            lsd_detected INTEGER,
            image_path   TEXT,
            scanned_at   TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertScan(Prediction p) async {
    final d = await db;
    return d.insert('scans', p.toMap());
  }

  Future<List<Map<String, dynamic>>> getAllScans() async {
    final d = await db;
    return d.query('scans', orderBy: 'scanned_at DESC');
  }

  Future<void> deleteScan(int id) async {
    final d = await db;
    await d.delete('scans', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final d = await db;
    await d.delete('scans');
  }
}