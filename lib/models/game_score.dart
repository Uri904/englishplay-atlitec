/// Representa el resultado de una partida de un alumno en un mini-juego.
class GameScore {
  final int? id;
  final String playerName;
  final String module; // "Body Parts" | "Irregular Verbs"
  final String gameName; // "Drag & Drop Anatomy" | "Memory Match" | "Quiz Veloz"
  final int points;
  final int stars; // 1, 2 o 3
  final String dateIso;

  GameScore({
    this.id,
    required this.playerName,
    required this.module,
    required this.gameName,
    required this.points,
    required this.stars,
    required this.dateIso,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'playerName': playerName,
      'module': module,
      'gameName': gameName,
      'points': points,
      'stars': stars,
      'dateIso': dateIso,
    };
  }

  factory GameScore.fromMap(Map<String, dynamic> map) {
    return GameScore(
      id: map['id'] as int?,
      playerName: map['playerName'] as String,
      module: map['module'] as String,
      gameName: map['gameName'] as String,
      points: map['points'] as int,
      stars: map['stars'] as int,
      dateIso: map['dateIso'] as String,
    );
  }
}
