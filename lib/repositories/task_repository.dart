import 'package:task/data/database.dart';
import 'package:task/models/task.dart';

class TaskRepository {
  final _db = AppDatabase.instance;
  static const table = 'tasks';

  Future<int> create(Task task) async => _db.insert(table, task.toMap());

  Future<List<Task>> all() async {
    final rows = await _db.query(table, orderBy: 'created_at DESC');
    return rows.map(Task.fromMap).toList();
  }

  Future<Task?> byId(int id) async {
    final rows = await _db.query(table, where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null; return Task.fromMap(rows.first);
  }

  Future<void> setStatus(int id, String status) async {
    await _db.update(table, {'status': status}, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> delete(int id) async {
    await _db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> update(Task t) async {
    await _db.update(table, t.toMap(), where: 'id = ?', whereArgs: [t.id]);
  }
}