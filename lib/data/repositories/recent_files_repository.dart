import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/recent_file.dart';

class RecentFilesRepository {
  static const _dbName = 'mergeforge.db';
  static const _version = 1;
  static const _table = 'recent_files';

  Database? _db;

  Future<Database> get _database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      p.join(dbPath, _dbName),
      version: _version,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE $_table (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          path TEXT NOT NULL,
          name TEXT NOT NULL,
          size_bytes INTEGER NOT NULL,
          page_count INTEGER NOT NULL,
          operation TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      '''),
    );
  }

  Future<int> insert(RecentFile f) async {
    final db = await _database;
    return db.insert(_table, f.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<RecentFile>> getAll({int limit = 20}) async {
    final db = await _database;
    final rows = await db.query(_table,
        orderBy: 'created_at DESC', limit: limit);
    return rows.map(RecentFile.fromMap).toList();
  }

  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await _database;
    await db.delete(_table);
  }
}
