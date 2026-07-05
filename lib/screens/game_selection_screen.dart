import 'package:flutter/material.dart';
import '../games/drag_drop_anatomy_screen.dart';
import '../games/memory_match_screen.dart';
import '../games/quiz_veloz_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final isBodyParts = module == 'Body Parts';

    return Scaffold(
      appBar: AppBar(title: Text(module)),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(20),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          if (isBodyParts)
            _GameTile(
              title: 'Drag & Drop\nAnatomy',
              icon: Icons.extension,
              color: Colors.orange,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DragDropAnatomyScreen(playerName: playerName),
                ),
              ),
            ),
          if (isBodyParts)
            _GameTile(
              title: 'Memory\nMatch',
              icon: Icons.grid_view,
              color: Colors.pinkAccent,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MemoryMatchScreen(playerName: playerName),
                ),
              ),
            ),
          _GameTile(
            title: 'Quiz\nVeloz',
            icon: Icons.bolt,
            color: Colors.blue,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => QuizVelozScreen(
                  playerName: playerName,
                  module: module,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GameTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _GameTile({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 44, color: color),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
