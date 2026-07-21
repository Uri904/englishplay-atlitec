import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/audio_service.dart';
import 'game_selection_screen.dart';

/// Pantalla 2 - Módulos.
/// El alumno elige entre "Body Parts" o "Irregular Verbs".
class ModuleSelectionScreen extends StatelessWidget {
  final String playerName;
  const ModuleSelectionScreen({super.key, required this.playerName});

  void _goToModule(BuildContext context, String module) {
    AudioService.instance.playTap();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => GameSelectionScreen(
          playerName: playerName,
          module: module,
        ),
      ),
    );
  }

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
                subtitle: 'Partes del cuerpo',
                icon: Icons.accessibility_new_rounded,
                color: Colors.teal,
                onTap: () => _goToModule(context, 'Body Parts'),
              ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.2, end: 0),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _ModuleCard(
                title: 'Irregular Verbs',
                subtitle: 'Verbos irregulares',
                icon: Icons.auto_stories_rounded,
                color: Colors.deepPurple,
                onTap: () => _goToModule(context, 'Irregular Verbs'),
              )
                  .animate()
                  .fadeIn(delay: 150.ms, duration: 400.ms)
                  .slideX(begin: 0.2, end: 0, delay: 150.ms),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ModuleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ModuleCard> createState() => _ModuleCardState();
}

class _ModuleCardState extends State<_ModuleCard> {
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
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: widget.color.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(widget.icon, size: 48, color: widget.color),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
