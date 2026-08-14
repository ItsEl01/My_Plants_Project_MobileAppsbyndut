import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user.dart';
import '../models/plant.dart';
import '../models/growth_record.dart';

class DatabaseHelper {
  // Membuat satu instance DatabaseHelper.
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Getter untuk mendapatkan database.
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB('my_plants.db');

    return _database!;
  }

  // Membuka database SQLite.
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Membuat tabel ketika database pertama kali dibuat.
  Future<void> _createDB(
    Database db,
    int version,
  ) async {
    // Tabel users.
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Tabel plants.
    await db.execute('''
      CREATE TABLE plants (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        age INTEGER NOT NULL,
        height REAL NOT NULL,
        location TEXT NOT NULL,
        description TEXT,
        image_url TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await _createGrowthRecordsTable(db);
  }

  Future<void> _upgradeDB(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await _createGrowthRecordsTable(db);
    }
  }

  Future<void> _createGrowthRecordsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS growth_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plant_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        height REAL NOT NULL,
        leaf_count INTEGER NOT NULL,
        note TEXT,
        image_url TEXT,
        FOREIGN KEY (plant_id) REFERENCES plants (id) ON DELETE CASCADE
      )
    ''');
  }

  // =========================
  // USER
  // =========================

  // Menyimpan user baru.
  Future<int> insertUser(User user) async {
    final db = await database;

    return await db.insert(
      'users',
      user.toMap(),
    );
  }

  // Mengecek apakah username sudah digunakan.
  Future<bool> usernameExists(String username) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    return result.isNotEmpty;
  }

  // Mencari user berdasarkan username dan password.
  Future<Map<String, dynamic>?> loginUser(
    String username,
    String password,
  ) async {
    final db = await database;

    final result = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // =========================
  // PLANT
  // =========================

  // Menambahkan tanaman baru.
  Future<int> insertPlant(Plant plant) async {
    final db = await database;

    return await db.insert(
      'plants',
      plant.toMap(),
    );
  }

  // Mengambil semua tanaman milik user tertentu.
  Future<List<Map<String, dynamic>>> getPlants(int userId) async {
    final db = await database;

    return await db.query(
      'plants',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
  }

  // Mengambil satu tanaman berdasarkan ID.
  Future<Map<String, dynamic>?> getPlantById(int id) async {
    final db = await database;

    final result = await db.query(
      'plants',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (result.isNotEmpty) {
      return result.first;
    }

    return null;
  }

  // Mengubah data tanaman.
  Future<int> updatePlant(Plant plant) async {
    final db = await database;

    return await db.update(
      'plants',
      plant.toMap(),
      where: 'id = ?',
      whereArgs: [plant.id],
    );
  }

  // Menghapus tanaman.
  Future<int> deletePlant(int id) async {
    final db = await database;

    await db.delete(
      'growth_records',
      where: 'plant_id = ?',
      whereArgs: [id],
    );

    return await db.delete(
      'plants',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // =========================
  // GROWTH RECORD
  // =========================

  Future<int> insertGrowthRecord(GrowthRecord record) async {
    final db = await database;

    return await db.insert(
      'growth_records',
      record.toMap(),
    );
  }

  Future<List<GrowthRecord>> getGrowthRecords(int plantId) async {
    final db = await database;

    final result = await db.query(
      'growth_records',
      where: 'plant_id = ?',
      whereArgs: [plantId],
      orderBy: 'date DESC, id DESC',
    );

    return result.map((item) => GrowthRecord.fromMap(item)).toList();
  }

  Future<int> deleteGrowthRecord(int id) async {
    final db = await database;

    return await db.delete(
      'growth_records',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Menutup database.
  Future<void> close() async {
    final db = await database;

    await db.close();
  }
}
