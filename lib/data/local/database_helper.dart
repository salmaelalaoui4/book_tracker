import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/book.dart';
import '../../models/user_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('book_tracker.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('DROP TABLE IF EXISTS books');
          await _createDB(db, newVersion);
        }
      },
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      email TEXT NOT NULL UNIQUE,
      password TEXT NOT NULL
    )
  ''');

    await db.execute('''
    CREATE TABLE books (
      id TEXT,
      title TEXT,
      author TEXT,
      thumbnail TEXT,
      pageCount INTEGER,
      currentPage INTEGER,
      status TEXT,
      description TEXT,
      user_id INTEGER,
      PRIMARY KEY (id, user_id),
      FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE
    )
  ''');
  }


  // ================= Users =================
  Future<int> insertUser(User user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<User?> getUser(String email, String password) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  Future<User?> getUserById(int id) async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return User.fromMap(maps.first);
    return null;
  }

  // ================= Books =================
  Future<int> insertBook(Book book, {required int userId}) async {
    final db = await instance.database;
    final map = book.toMap();
    map['user_id'] = userId;
    return await db.insert('books', map,
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateBook(Book book) async {
    final db = await instance.database;
    return db.update(
      'books',
      book.toMap(),
      where: 'id = ?',
      whereArgs: [book.id],
    );
  }

  Future<int> deleteBook(String id) async {
    final db = await instance.database;
    return db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Book>> getBooksForUser(int userId) async {
    final db = await database;
    final maps = await db.query('books', where: 'user_id = ?', whereArgs: [userId]);
    return maps.map((e) => Book.fromMap(e)).toList();
  }

  Future<int> insertBookForUser(Book book, int userId) async {
    final db = await database;
    final map = book.toMap();
    map['user_id'] = userId;
    return db.insert('books', map, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Book>> getAllBooks() async {
    final db = await database;
    final maps = await db.query('books');
    return maps.map((e) => Book.fromMap(e)).toList();
  }


}
