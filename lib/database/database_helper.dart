// lib/database/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

class DatabaseHelper {
  static const _databaseName = "MyNotes_v3.db";
  static const _databaseVersion = 1;
  static const table = 'notes';

  // Đảm bảo chỉ có 1 instance của DatabaseHelper được tạo ra (Singleton Pattern)
  DatabaseHelper._privateConstructor();
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Mở kết nối và tạo bảng nếu chưa có
  _initDatabase() async {
    String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(path,
        version: _databaseVersion,
        onCreate: _onCreate);
  }

  // Câu lệnh SQL tạo bảng
  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE $table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            color INTEGER NOT NULL,
            createdAt TEXT NOT NULL
          )
          ''');
  }

  // 1. THÊM GHI CHÚ
  Future<int> insert(Note note) async {
    Database db = await instance.database;
    return await db.insert(table, note.toMap());
  }

  // 2. LẤY DANH SÁCH (Sắp xếp mới nhất lên đầu)
  Future<List<Note>> getAllNotes() async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(table, orderBy: "id DESC");
    return List.generate(maps.length, (i) {
      return Note.fromMap(maps[i]);
    });
  }

  // 3. CẬP NHẬT GHI CHÚ
  Future<int> update(Note note) async {
    Database db = await instance.database;
    return await db.update(table, note.toMap(), where: 'id = ?', whereArgs: [note.id]);
  }

  // 4. XÓA GHI CHÚ
  Future<int> delete(int id) async {
    Database db = await instance.database;
    return await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}