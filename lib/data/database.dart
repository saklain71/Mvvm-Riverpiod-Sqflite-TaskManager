
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final instance = AppDatabase._();

  Database? _db;
  Database get db => _db!;

  Future<void> init() async {
    if (_db != null) return;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'tasks.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            start_date TEXT NOT NULL,
            end_date TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'todo',
            created_at TEXT NOT NULL
          );
        ''');
      },
    );
  }

  Future<int> insert(String table, Map<String, dynamic> data) => db.insert(table, data);
  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<Object?>? whereArgs, String? orderBy})
  => db.query(table, where: where, whereArgs: whereArgs, orderBy: orderBy);
  Future<int> update(String table, Map<String, dynamic> data, {required String where, required List<Object?> whereArgs})
  => db.update(table, data, where: where, whereArgs: whereArgs);
  Future<int> delete(String table, {required String where, required List<Object?> whereArgs})
  => db.delete(table, where: where, whereArgs: whereArgs);
}