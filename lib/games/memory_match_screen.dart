import 'dart:math';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/game_score.dart';
import '../screens/results_screen.dart';

class _MemoryCard {
  final int pairId;
  final bool isIcon; // true = muestra ícono, false = muestra texto
  final IconData? icon;
  final String? text;
  bool revealed = false;
  bool matched = false;

  _MemoryCard({
    required this.pairId,
    required this.isIcon,
    this.icon,
    this.text,
  });
}

const Map<int, Map<String, dynamic>> _pairsData = {
  0: {'name': 'Head', 'icon': Icons.face_retouching_natural},
  1: {'name': 'Arm', 'icon': Icons.pan_tool_alt},
  2: {'name': 'Leg', 'icon': Icons.directions_walk},
  3: {'name': 'Torso', 'icon': Icons.accessibility_new},
  4: {'name': 'Foot', 'icon': Icons.directions_run},
  5: {'name': 'Hand', 'icon': Icons.back_hand},
};

/// Juego 2: Memory Match.
/// El alumno voltea tarjetas para emparejar el ícono de la parte del
/// cuerpo con su nombre en inglés.
class MemoryMatchScreen extends StatefulWidget {
  final String playerName;
  const MemoryMatchScreen({super.key, required this.playerName});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  late List<_MemoryCard> _cards;
  int? _firstIndex;
  bool _busy = false;
  int _moves = 0;
  int _matchesFound = 0;
  int _points = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _setupCards();
  }

  void _setupCards() {
    final cards = <_MemoryCard>[];
    _pairsData.forEach((pairId, data) {
      cards.add(_MemoryCard(pairId: pairId, isIcon: true, icon: data['icon'] as IconData));
      cards.add(_MemoryCard(pairId: pairId, isIcon: false, text: data['name'] as String));
    });
    cards.shuffle(Random());
    setState(() {
      _cards = cards;
      _firstIndex = null;
      _busy = false;
      _moves = 0;
      _matchesFound = 0;
      _points = 0;
      _finished = false;
    });
  }

  Future<void> _onCardTap(int index) async {
    if (_busy || _cards[index].revealed || _cards[index].matched) return;

    setState(() => _cards[index].revealed = true);

    if (_firstIndex == null) {
      _firstIndex = index;
      return;
    }

    _busy = true;
    _moves++;
    final first = _cards[_firstIndex!];
    final second = _cards[index];

    if (first.pairId == second.pairId) {
      setState(() {
        first.matched = true;
        second.matched = true;
        _matchesFound++;
        _points += 200;
      });
      _firstIndex = null;
      _busy = false;
      if (_matchesFound == _pairsData.length) {
        await _endGame();
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 700));
      setState(() {
        first.revealed = false;
        second.revealed = false;
      });
      _firstIndex = null;
      _busy = false;
    }
  }

  Future<void> _endGame() async {
    if (_finished) return;
    _finished = true;

    // Menos movimientos = mejor desempeño (mínimo posible = número de pares).
    final minMoves = _pairsData.length;
    int stars;
    if (_moves <= minMoves + 2) {
      stars = 3;
    } else if (_moves <= minMoves + 5) {
      stars = 2;
    } else {
      stars = 1;
    }

    await DatabaseHelper.instance.insertScore(
      GameScore(
        playerName: widget.playerName,
        module: 'Body Parts',
        gameName: 'Memory Match',
        points: _points,
        stars: stars,
        dateIso: DateTime.now().toIso8601String(),
      ),
    );

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          gameName: 'Memory Match',
          points: _points,
          stars: stars,
          onRetry: _setupCards,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Memory Match'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Text('Movimientos: $_moves'),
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
            Expanded(
              child: GridView.builder(
                itemCount: _cards.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final card = _cards[index];
                  final showFace = card.revealed || card.matched;

                  return GestureDetector(
                    onTap: () => _onCardTap(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: card.matched
                            ? Colors.green.withOpacity(0.25)
                            : showFace
                                ? Colors.white
                                : Colors.indigo,
                        border: Border.all(
                          color: card.matched ? Colors.green : Colors.indigo,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: showFace
                            ? (card.isIcon
                                ? Icon(card.icon, size: 32, color: Colors.indigo)
                                : Text(
                                    card.text!,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 14),
                                  ))
                            : const Icon(Icons.help_outline, color: Colors.white, size: 28),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
