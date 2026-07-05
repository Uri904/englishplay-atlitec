import 'package:flutter/material.dart';
import 'game_selection_screen.dart';

/// Pantalla 2 - Módulos.
/// El alumno elige entre "Body Parts" o "Irregular Verbs".
class ModuleSelectionScreen extends StatelessWidget {
  final String playerName;
  const ModuleSelectionScreen({super.key, required this.playerName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hola, $playerName')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            Expanded(
              child: _ModuleCard(
                title: 'Body Parts',
                icon: Icons.accessibility_new,
                color: Colors.teal,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GameSelectionScreen(
                      playerName: playerName,
                      module: 'Body Parts',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _ModuleCard(
                title: 'Irregular Verbs',
                icon: Icons.menu_book,
                color: Colors.deepPurple,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => GameSelectionScreen(
                      playerName: playerName,
                      module: 'Irregular Verbs',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 56, color: color),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
