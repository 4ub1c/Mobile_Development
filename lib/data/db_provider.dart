import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'calculation_record.dart';

class DBProvider {
  DBProvider._privateConstructor();

  static final DBProvider instance = DBProvider._privateConstructor();

  Database? _database;

  // Возвращает уже открытую базу или создаёт её при первом обращении
  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDB();
    return _database!;
  }

  // Определяет путь и открывает базу данных
  Future<Database> _initDB() async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String databasePath = join(directory.path, 'calculator_history.db');

    return openDatabase(
      databasePath,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Создаёт таблицу истории расчётов
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE calculations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        a REAL NOT NULL,
        b REAL NOT NULL,
        sum_value REAL NOT NULL,
        a3 REAL NOT NULL,
        term1 REAL NOT NULL,
        term2 REAL NOT NULL,
        b3 REAL NOT NULL,
        cube_of_sum REAL NOT NULL,
        expansion_sum REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // CREATE добавляет новый расчёт и возвращает его ID
  Future<int> insertCalculation(CalculationRecord record) async {
    final Database db = await database;
    return db.insert('calculations', record.toMap());
  }

  // READ получает все расчёты, начиная с последнего
  Future<List<CalculationRecord>> getAllCalculations() async {
    final Database db = await database;
    final List<Map<String, Object?>> maps = await db.query(
      'calculations',
      orderBy: 'id DESC',
    );

    return maps.map(CalculationRecord.fromMap).toList();
  }

  // READ получает одну запись по её ID
  Future<CalculationRecord?> getCalculationById(int id) async {
    final Database db = await database;
    final List<Map<String, Object?>> maps = await db.query(
      'calculations',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) {
      return null;
    }

    return CalculationRecord.fromMap(maps.first);
  }

  // UPDATE обновляет существующую запись
  Future<int> updateCalculation(CalculationRecord record) async {
    if (record.id == null) {
      throw ArgumentError('Для обновления записи необходим ID.');
    }

    final Database db = await database;
    return db.update(
      'calculations',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  // DELETE удаляет одну запись по ID
  Future<int> deleteCalculation(int id) async {
    final Database db = await database;
    return db.delete(
      'calculations',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE удаляет все записи истории
  Future<int> deleteAllCalculations() async {
    final Database db = await database;
    return db.delete('calculations');
  }
}
