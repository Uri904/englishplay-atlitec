import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/game_score.dart';
import '../screens/results_screen.dart';

class _BodyPart {
  final String name; // en inglés, lo que el alumno debe arrastrar
  final IconData icon;
  const _BodyPart(this.name, this.icon);
}

const List<_BodyPart> _bodyParts = [
  _BodyPart('Head', Icons.face_retouching_natural),
  _BodyPart('Arm', Icons.pan_tool_alt),
  _BodyPart('Leg', Icons.directions_walk),
  _BodyPart('Torso', Icons.accessibility_new),
  _BodyPart('Foot', Icons.directions_run),
  _BodyPart('Hand', Icons.back_hand),
];

/// Juego 1: Drag & Drop Anatomy.
/// El alumno arrastra la etiqueta correcta (en inglés) sobre el ícono
/// de la parte del cuerpo correspondiente.
class DragDropAnatomyScreen extends StatefulWidget {
  final String playerName;
  const DragDropAnatomyScreen({super.key, required this.playerName});

  @override
  State<DragDropAnatomyScreen> createState() => _DragDropAnatomyScreenState();
}

class _DragDropAnatomyScreenState extends State<DragDropAnatomyScreen> {
  static const int _startSeconds = 45;
  static const int _startLives = 3;

  late List<String> _shuffledLabels;
  final Map<String, bool> _matched = {}; // name -> matched?
  final Set<String> _usedLabels = {};

  int _secondsLeft = _startSeconds;
  int _lives = _startLives;
  int _points = 0;
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _shuffledLabels = _bodyParts.map((p) => p.name).toList()..shuffle(Random());
    for (final p in _bodyParts) {
      _matched[p.name] = false;
    }
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_finished) return;
      setState(() {
        _secondsLeft--;
      });
      if (_secondsLeft <= 0) {
        _endGame();
      }
    });
  }

  void _onCorrectDrop(String partName) {
    setState(() {
      _matched[partName] = true;
      _usedLabels.add(partName);
      _points += 250;
    });
    if (_matched.values.every((v) => v)) {
      _endGame();
    }
  }

  void _onWrongDrop() {
    setState(() {
      _lives--;
    });
    if (_lives <= 0) {
      _endGame();
    }
  }

  Future<void> _endGame() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();

    final matchedCount = _matched.values.where((v) => v).length;
    final total = _bodyParts.length;
    int stars;
    if (matchedCount == total && _lives == _startLives) {
      stars = 3;
    } else if (matchedCount == total) {
      stars = 2;
    } else if (matchedCount >= (total / 2)) {
      stars = 1;
    } else {
      stars = 0;
    }

    await DatabaseHelper.instance.insertScore(
      GameScore(
        playerName: widget.playerName,
        module: 'Body Parts',
        gameName: 'Drag & Drop Anatomy',
        points: _points,
        stars: stars,
        dateIso: DateTime.now().toIso8601String(),
      ),
    );

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          gameName: 'Drag & Drop Anatomy',
          points: _points,
          stars: stars,
          onRetry: _resetGame,
        ),
      ),
    );
  }

  void _resetGame() {
    setState(() {
      _shuffledLabels = _bodyParts.map((p) => p.name).toList()..shuffle(Random());
      _matched.updateAll((key, value) => false);
      _usedLabels.clear();
      _secondsLeft = _startSeconds;
      _lives = _startLives;
      _points = 0;
      _finished = false;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Drag & Drop Anatomy'),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Center(
              child: Row(
                children: [
                  const Icon(Icons.timer, size: 20),
                  const SizedBox(width: 4),
                  Text('$_secondsLeft s'),
                  const SizedBox(width: 16),
                  ...List.generate(
                    _startLives,
                    (i) => Icon(
                      i < _lives ? Icons.favorite : Icons.favorite_border,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Puntos: $_points',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            // Zonas de destino (íconos de partes del cuerpo)
            Expanded(
              flex: 2,
              child: GridView.count(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: _bodyParts.map((part) {
                  final isMatched = _matched[part.name] ?? false;
                  return DragTarget<String>(
                    onWillAcceptWithDetails: (details) => !isMatched,
                    onAcceptWithDetails: (details) {
                      if (details.data == part.name) {
                        _onCorrectDrop(part.name);
                      } else {
                        _onWrongDrop();
                      }
                    },
                    builder: (context, candidateData, rejectedData) {
                      return Container(
                        decoration: BoxDecoration(
                          color: isMatched
                              ? Colors.green.withOpacity(0.2)
                              : Colors.blueGrey.withOpacity(0.08),
                          border: Border.all(
                            color: isMatched ? Colors.green : Colors.blueGrey,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(part.icon, size: 36,
                                color: isMatched ? Colors.green : Colors.blueGrey),
                            const SizedBox(height: 4),
                            if (isMatched)
                              Text(part.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),
            const Divider(height: 32),
            const Text('Arrastra la palabra correcta:',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            // Etiquetas arrastrables
            Expanded(
              flex: 1,
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: _shuffledLabels.where((l) => !_usedLabels.contains(l)).map((label) {
                  return Draggable<String>(
                    data: label,
                    feedback: _LabelChip(label: label, dragging: true),
                    childWhenDragging: _LabelChip(label: label, faded: true),
                    child: _LabelChip(label: label),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelChip extends StatelessWidget {
  final String label;
  final bool dragging;
  final bool faded;

  const _LabelChip({
    required this.label,
    this.dragging = false,
    this.faded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: dragging ? 6 : 2,
      borderRadius: BorderRadius.circular(24),
      color: faded ? Colors.grey.shade300 : Colors.orangeAccent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Text(
          label,
          style: TextStyle(
            color: faded ? Colors.grey.shade600 : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
