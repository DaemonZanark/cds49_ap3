import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io'; // NOUVEAU : Import pour Directory et File
import '../models/score.dart';

class DatabaseService {
  static const _databaseName = "scores.db";
  static const _databaseVersion = 3; 

  static const table = 'scores';

  static const columnId = 'id';
  static const columnApiResultatId = 'apiResultatId';
  static const columnScore = 'score';
  static const columnNbQuestions = 'nbQuestions';
  static const columnDate = 'date';
  static const columnCategorieId = 'categorieId';
  static const columnUserId = 'userId';

  DatabaseService._privateConstructor();
  static final DatabaseService instance = DatabaseService._privateConstructor();

  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  _initDatabase() async {
    // Obtenir le chemin de base des bases de données
    final databasesPath = await getDatabasesPath();
    
    // NOUVEAU : Créer le répertoire s'il n'existe pas
    final directory = Directory(databasesPath);
    if (!await directory.exists()) {
      await directory.create(recursive: true);
      print("Répertoire de la base de données créé: $databasesPath");
    }

    final path = join(databasesPath, _databaseName);
    print("Chemin de la base de données: $path"); // NOUVEAU : Log le chemin d'accès

    return await openDatabase(path,
        version: _databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
          CREATE TABLE ${table} (
            ${columnId} INTEGER PRIMARY KEY AUTOINCREMENT,
            ${columnApiResultatId} INTEGER UNIQUE DEFAULT NULL,
            ${columnScore} INTEGER NOT NULL,
            ${columnNbQuestions} INTEGER NOT NULL,
            ${columnDate} TEXT NOT NULL,
            ${columnCategorieId} INTEGER,
            ${columnUserId} INTEGER NOT NULL
          )
          ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE ${table} ADD COLUMN ${columnApiResultatId} INTEGER UNIQUE DEFAULT NULL;');
    }
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE ${table} ADD COLUMN ${columnUserId} INTEGER NOT NULL DEFAULT 0;');
    }
  }

  Future<int> insert(Score score) async {
    Database db = await instance.database;
    return await db.insert(table, score.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> insertBatch(List<Score> scores) async {
    Database db = await instance.database;
    await db.transaction((txn) async {
      for (var score in scores) {
        await txn.insert(table, score.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      }
    });
  }

  Future<List<Score>> getScores(int userId, {String? orderBy, int? limit}) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
        table,
        where: '${columnUserId} = ?',
        whereArgs: [userId],
        orderBy: orderBy,
        limit: limit
    );

    return List.generate(maps.length, (i) {
      return Score.fromDbMap(maps[i]);
    });
  }

  Future<bool> doesScoreExistByApiId(int? apiResultatId) async {
    if (apiResultatId == null) {
      return false;
    }
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      columns: [columnApiResultatId],
      where: '${columnApiResultatId} = ?',
      whereArgs: [apiResultatId],
    );
    return maps.isNotEmpty;
  }

  Future<List<Score>> getScoresInDateRange(int userId, DateTime start, DateTime end) async {
    Database db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query(
      table,
      where: '${columnUserId} = ? AND ${columnDate} BETWEEN ? AND ?',
      whereArgs: [userId, start.toIso8601String(), end.toIso8601String()],
      orderBy: '$columnDate DESC',
    );

    return List.generate(maps.length, (i) {
      return Score.fromDbMap(maps[i]);
    });
  }

  Future<double?> getAverageScore(int userId) async {
    Database db = await instance.database;
    var result = await db.rawQuery("SELECT AVG($columnScore) as avg FROM $table WHERE $columnUserId = ?", [userId]);
    return result.first['avg'] as double?;
  }

  Future<void> deleteAllScores() async {
    Database db = await instance.database;
    await db.delete(table);
  }

  Future<void> deleteScoresForUser(int userId) async {
    Database db = await instance.database;
    await db.delete(table, where: '${columnUserId} = ?', whereArgs: [userId]);
  }
}
