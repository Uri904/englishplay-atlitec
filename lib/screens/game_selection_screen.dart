import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../games/drag_drop_anatomy_screen.dart';
import '../games/memory_match_screen.dart';
import '../games/quiz_veloz_screen.dart';
import '../services/audio_service.dart';

/// Pantalla 3 - Selección de juego.
/// Muestra los mini-juegos disponibles según el módulo elegido.
class GameSelectionScreen extends StatelessWidget {
  final String playerName;
  final String module; // "Body Parts" | "Irregular Verbs"

  const GameSelectionScreen({
    super.key,
    required this.playerName,
    required this.module,
  });

  void _openGame(BuildContext context, Widget screen) {
    AudioService.instance.playTap();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final isBodyParts = module == 'Body Parts';

    final tiles = <Widget>[
      if (isBodyParts)
        _GameTile(
          title: 'Drag & Drop\nAnatomy',
          subtitle: 'Arrastra y suelta',
          icon: Icons.open_with_rounded,
          color: Colors.orange,
          onTap: () => _openGame(
            context,
            DragDropAnatomyScreen(playerName: playerName),
          ),
        ),
      if (isBodyParts)
        _GameTile(
          title: 'Memory\nMatch',
          subtitle: 'Encuentra las parejas',
          icon: Icons.psychology_alt_rounded,
          color: Colors.pinkAccent,
          onTap: () => _openGame(
            context,
            MemoryMatchScreen(playerName: playerName),
          ),
        ),
      _GameTile(
        title: 'Quiz\nVeloz',
        subtitle: 'Responde a tiempo',
        icon: Icons.timer_rounded,
        color: Colors.blue,
        onTap: () => _openGame(
          context,
          QuizVelozScreen(playerName: playerName, module: module),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(module)),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(20),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          for (int i = 0; i < tiles.length; i++)
            tiles[i]
                .animate()
                .fadeIn(delay: (i * 120).ms, duration: 400.ms)
                .slideY(begin: 0.15, end: 0, delay: (i * 120).ms, duration: 400.ms),
        ],
      ),
    );
  }
}

class _GameTile extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GameTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_GameTile> createState() => _GameTileState();
}

class _GameTileState extends State<_GameTile> {
  double _scale = 1;

  void _setPressed(bool pressed) {
    setState(() => _scale = pressed ? 0.95 : 1);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _scale,
        duration: const Duration(milliseconds: 100),
        child: Card(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: widget.color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(widget.icon, size: 36, color: widget.color),
              ),
              const SizedBox(height: 12),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
