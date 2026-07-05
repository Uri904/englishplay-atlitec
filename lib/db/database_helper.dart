import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/game_score.dart';

/// Maneja la base de datos local SQLite para guardar el progreso
/// de cada alumno de forma offline (según la propuesta: Progreso Local).
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'english_play.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE scores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            playerName TEXT NOT NULL,
            module TEXT NOT NULL,
            gameName TEXT NOT NULL,
            points INTEGER NOT NULL,
            stars INTEGER NOT NULL,
            dateIso TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE players (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL UNIQUE,
            lastPlayedIso TEXT NOT NULL
          )
        ''');
      },
    );
  }

  /// Crea o actualiza el registro del jugador (pantalla de nombre).
  Future<void> upsertPlayer(String name) async {
    final db = await database;
    await db.insert(
      'players',
      {
        'name': name,
        'lastPlayedIso': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Guarda el resultado de una partida.
  Future<int> insertScore(GameScore score) async {
    final db = await database;
    return await db.insert('scores', score.toMap());
  }

  /// Recupera el historial de puntuaciones de un jugador específico.
  Future<List<GameScore>> getScoresForPlayer(String playerName) async {
    final db = await database;
    final result = await db.query(
      'scores',
      where: 'playerName = ?',
      whereArgs: [playerName],
      orderBy: 'id DESC',
    );
    return result.map((row) => GameScore.fromMap(row)).toList();
  }

  /// Suma total de puntos de un jugador (para mostrar progreso general).
  Future<int> getTotalPoints(String playerName) async {
    final scores = await getScoresForPlayer(playerName);
    return scores.fold<int>(0, (sum, s) => sum + s.points);
  }
}
