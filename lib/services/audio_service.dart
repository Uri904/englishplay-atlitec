import 'package:audioplayers/audioplayers.dart';

/// Servicio centralizado de sonido, reutilizable en toda la app
/// (pantallas de inicio, juegos, resultados, etc.).
///
/// IMPORTANTE: usa PlayerMode.lowLatency + precarga (setSourceAsset)
/// para que los efectos de UI suenen al instante. Si solo se reproduce
/// con AssetSource(...) en cada llamada, Android tiene que decodificar
/// el archivo cada vez -> se siente atrasado. Precargando una sola vez
/// al inicio, luego solo "rebobina y reproduce", casi sin latencia.
///
/// Si un archivo de sonido no existe todavía, falla en silencio (no
/// truena la app) para no bloquear el desarrollo.
class AudioService {
  AudioService._internal();
  static final AudioService instance = AudioService._internal();

  static const Map<String, String> _files = {
    'tap': 'tap.mp3',
    'success': 'success.mp3',
    'error': 'error.mp3',
    'win': 'win.mp3',
  };

  final Map<String, AudioPlayer> _players = {};
  bool _ready = false;
  bool _soundEnabled = true;

  bool get soundEnabled => _soundEnabled;
  void toggleSound(bool enabled) => _soundEnabled = enabled;

  /// Llama esto UNA vez al arrancar la app (en main.dart) para precargar
  /// todos los sonidos y evitar el retraso en el primer uso de cada uno.
  Future<void> init() async {
    if (_ready) return;
    for (final entry in _files.entries) {
      final player = AudioPlayer(playerId: entry.key);
      try {
        await player.setPlayerMode(PlayerMode.lowLatency);
        await player.setReleaseMode(ReleaseMode.stop);
        await player.setSourceAsset('sounds/${entry.value}');
      } catch (_) {
        // El archivo aún no existe o no se pudo precargar: se ignora
        // y simplemente no sonará hasta que exista.
      }
      _players[entry.key] = player;
    }
    _ready = true;
  }

  Future<void> _play(String key) async {
    if (!_soundEnabled) return;
    final player = _players[key];
    if (player == null) return;
    try {
      await player.seek(Duration.zero);
      await player.resume();
    } catch (_) {
      // Silencioso a propósito.
    }
  }

  Future<void> playTap() => _play('tap');
  Future<void> playSuccess() => _play('success');
  Future<void> playError() => _play('error');
  Future<void> playWin() => _play('win');

  /// Libera los reproductores (opcional, por si algún día lo necesitas
  /// al cerrar la app por completo).
  Future<void> dispose() async {
    for (final player in _players.values) {
      await player.dispose();
    }
    _players.clear();
    _ready = false;
  }
}
