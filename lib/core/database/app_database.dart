import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._init();
  static Database? _database;

  AppDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('smart_farm.db');
    return _database!;
  }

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

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE farm_animals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        age TEXT NOT NULL,
        risk_level TEXT NOT NULL DEFAULT 'Unknown',
        disease_type TEXT NOT NULL DEFAULT 'Not diagnosed',
        disease_duration TEXT NOT NULL DEFAULT 'Unknown',
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE chat_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        content TEXT NOT NULL,
        role TEXT NOT NULL,
        is_error INTEGER NOT NULL DEFAULT 0,
        timestamp TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE plant_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        image_path TEXT,
        is_plant INTEGER NOT NULL DEFAULT 1,
        disease_name TEXT NOT NULL,
        confidence REAL NOT NULL,
        severity TEXT NOT NULL,
        description TEXT NOT NULL,
        treatment_advice TEXT NOT NULL,
        prevention_tips TEXT NOT NULL,
        analyzed_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE livestock_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        animal_id INTEGER,
        animal_type TEXT NOT NULL,
        symptoms TEXT NOT NULL,
        age_range TEXT NOT NULL,
        onset TEXT NOT NULL,
        condition_name TEXT NOT NULL,
        risk_level TEXT NOT NULL,
        actions TEXT NOT NULL,
        additional_info TEXT,
        diagnosed_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS chat_messages (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          content TEXT NOT NULL,
          role TEXT NOT NULL,
          is_error INTEGER NOT NULL DEFAULT 0,
          timestamp TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS plant_results (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          image_path TEXT,
          is_plant INTEGER NOT NULL DEFAULT 1,
          disease_name TEXT NOT NULL,
          confidence REAL NOT NULL,
          severity TEXT NOT NULL,
          description TEXT NOT NULL,
          treatment_advice TEXT NOT NULL,
          prevention_tips TEXT NOT NULL,
          analyzed_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS livestock_results (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          animal_id INTEGER,
          animal_type TEXT NOT NULL,
          symptoms TEXT NOT NULL,
          age_range TEXT NOT NULL,
          onset TEXT NOT NULL,
          condition_name TEXT NOT NULL,
          risk_level TEXT NOT NULL,
          actions TEXT NOT NULL,
          additional_info TEXT,
          diagnosed_at TEXT NOT NULL
        )
      ''');
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
