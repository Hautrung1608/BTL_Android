import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_transaction.dart';

/// Lớp truy cập cơ sở dữ liệu SQLite (singleton).
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'expense_manager.db';
  static const _table = 'transactions';

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            amount REAL NOT NULL,
            type TEXT NOT NULL,
            category_id TEXT NOT NULL,
            date INTEGER NOT NULL,
            note TEXT
          )
        ''');
        await db.execute('CREATE INDEX idx_${_table}_date ON $_table(date)');
      },
    );
  }

  Future<List<AppTransaction>> getAll() async {
    final db = await database;
    final rows = await db.query(_table, orderBy: 'date DESC, id DESC');
    return rows.map(AppTransaction.fromMap).toList();
  }

  Future<int> insert(AppTransaction tx) async {
    final db = await database;
    return db.insert(_table, tx.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<int>> insertMany(List<AppTransaction> list) async {
    final db = await database;
    final batch = db.batch();
    for (final tx in list) {
      batch.insert(_table, tx.toMap());
    }
    final results = await batch.commit();
    return results.cast<int>();
  }

  Future<int> update(AppTransaction tx) async {
    final db = await database;
    return db.update(_table, tx.toMap(), where: 'id = ?', whereArgs: [tx.id]);
  }

  Future<int> delete(int id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAll() async {
    final db = await database;
    return db.delete(_table);
  }
}
