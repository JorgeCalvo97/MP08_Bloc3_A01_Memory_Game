import 'package:shared_preferences/shared_preferences.dart';

/// Una clave independiente por dificultad; las temáticas comparten récord.
class ScoreStorage {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const levels = ['easy', 'medium', 'hard'];
  static const labels = {'easy': 'Fácil', 'medium': 'Medio', 'hard': 'Difícil'};

  String _key(String level) {
    if (!levels.contains(level)) {
      throw ArgumentError.value(level, 'level', 'Dificultad desconocida');
    }
    return 'high_score_$level';
  }

  Future<int> getHighScore(String level) async {
    return await _prefs.getInt(_key(level)) ?? 0;
  }

  /// Solo guarda si supera el récord de ESA dificultad.
  /// Devuelve true si hay un nuevo récord (y se debe celebrar).
  Future<bool> saveIfRecord(String level, int score) async {
    final previous = await getHighScore(level);
    if (score <= previous) return false;
    await _prefs.setInt(_key(level), score);
    return true;
  }

  Future<Map<String, int>> getAllHighScores() async {
    return {for (final level in levels) level: await getHighScore(level)};
  }
}
