import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

// Singleton pattern
class DbHelper {
  static final DbHelper instance = DbHelper._internal();
  static Database? _db;

  DbHelper._internal();

  Future<Database> get database async {
    if (_db != null) return _db!; // jika sudah ada, langsung pakai, kalau belum baru dibuat
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'agenda_nusantara.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tasks(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            description TEXT,
            dueDate TEXT NOT NULL,
            category TEXT NOT NULL,
            isDone INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', task.toMap());
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final result = await db.query('tasks', orderBy: 'dueDate ASC');
    return result.map((map) => Task.fromMap(map)).toList();
  }

  Future<void> updateDone(int id, bool isDone) async {
    final db = await database;
    await db.update(
      'tasks', 
      {'isDone': isDone ? 1 : 0}, 
      where: 'id = ?', // cari baris dengan id tertentu 
      whereArgs: [id], // nilai id yang dicari
    );
  }

  Future<void> deleteTask(int id) async {
    final db = await database;
    await db.delete(
      'tasks', 
      where: 'id = ?', 
      whereArgs: [id],
    );
  }
}