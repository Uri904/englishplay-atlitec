import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/game_score.dart';
import '../screens/results_screen.dart';

class _Question {
  final String prompt;
  final List<String> options;
  final int correctIndex;

  const _Question({
    required this.prompt,
    required this.options,
    required this.correctIndex,
  });
}

final List<_Question> _bodyPartsQuestions = [
  const _Question(
    prompt: '¿Cómo se dice "cabeza" en inglés?',
    options: ['Hand', 'Head', 'Foot', 'Arm'],
    correctIndex: 1,
  ),
  const _Question(
    prompt: '¿Cómo se dice "pierna" en inglés?',
    options: ['Leg', 'Torso', 'Hand', 'Head'],
    correctIndex: 0,
  ),
  const _Question(
    prompt: '¿Cómo se dice "mano" en inglés?',
    options: ['Foot', 'Hand', 'Arm', 'Leg'],
    correctIndex: 1,
  ),
  const _Question(
    prompt: '¿Cómo se dice "pie" en inglés?',
    options: ['Foot', 'Torso', 'Head', 'Hand'],
    correctIndex: 0,
  ),
  const _Question(
    prompt: '¿Cómo se dice "brazo" en inglés?',
    options: ['Leg', 'Arm', 'Foot', 'Torso'],
    correctIndex: 1,
  ),
  const _Question(
    prompt: '¿Cómo se dice "torso" en inglés?',
    options: ['Torso', 'Hand', 'Head', 'Leg'],
    correctIndex: 0,
  ),
];

final List<_Question> _irregularVerbsQuestions = [
  const _Question(
    prompt: '¿Cuál es el pasado de "go"?',
    options: ['Goed', 'Went', 'Gone', 'Going'],
    correctIndex: 1,
  ),
  const _Question(
    prompt: '¿Cuál es el pasado de "eat"?',
    options: ['Eated', 'Ate', 'Eaten', 'Eating'],
    correctIndex: 1,
  ),
  const _Question(
    prompt: '¿Cuál es el pasado de "see"?',
    options: ['Seed', 'Seen', 'Saw', 'Sawed'],
    correctIndex: 2,
  ),
  const _Question(
    prompt: '¿Cuál es el pasado de "take"?',
    options: ['Took', 'Taked', 'Taken', 'Taking'],
    correctIndex: 0,
  ),
  const _Question(
    prompt: '¿Cuál es el pasado de "write"?',
    options: ['Writed', 'Wrote', 'Written', 'Writing'],
    correctIndex: 1,
  ),
  const _Question(
    prompt: '¿Cuál es el pasado de "come"?',
    options: ['Comed', 'Came', 'Come', 'Coming'],
    correctIndex: 1,
  ),
];

/// Juego 3: Quiz Veloz.
/// Preguntas de opción múltiple con temporizador por pregunta.
/// Disponible para ambos módulos (Body Parts / Irregular Verbs).
class QuizVelozScreen extends StatefulWidget {
  final String playerName;
  final String module;

  const QuizVelozScreen({
    super.key,
    required this.playerName,
    required this.module,
  });

  @override
  State<QuizVelozScreen> createState() => _QuizVelozScreenState();
}

class _QuizVelozScreenState extends State<QuizVelozScreen> {
  static const int _secondsPerQuestion = 10;

  late List<_Question> _questions;
  int _currentIndex = 0;
  int _secondsLeft = _secondsPerQuestion;
  int _points = 0;
  int _correctAnswers = 0;
  int? _selectedOption;
  Timer? _timer;
  bool _finished = false;
  bool _answered = false;

  @override
  void initState() {
    super.initState();
    final bank = widget.module == 'Body Parts'
        ? List<_Question>.from(_bodyPartsQuestions)
        : List<_Question>.from(_irregularVerbsQuestions);
    bank.shuffle(Random());
    _questions = bank;
    _startQuestionTimer();
  }

  void _startQuestionTimer() {
    _secondsLeft = _secondsPerQuestion;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_finished || _answered) return;
      setState(() => _secondsLeft--);
      if (_secondsLeft <= 0) {
        _selectOption(null); // tiempo agotado = respuesta incorrecta
      }
    });
  }

  void _selectOption(int? optionIndex) {
    if (_answered) return;
    _answered = true;
    _timer?.cancel();

    final question = _questions[_currentIndex];
    final isCorrect = optionIndex != null && optionIndex == question.correctIndex;

    setState(() {
      _selectedOption = optionIndex;
      if (isCorrect) {
        _correctAnswers++;
        // Bonus por velocidad: más segundos restantes, más puntos.
        _points += 100 + (_secondsLeft * 10);
      }
    });

    Future.delayed(const Duration(milliseconds: 900), _nextQuestion);
  }

  void _nextQuestion() {
    if (_currentIndex + 1 >= _questions.length) {
      _endGame();
      return;
    }
    setState(() {
      _currentIndex++;
      _selectedOption = null;
      _answered = false;
    });
    _startQuestionTimer();
  }

  Future<void> _endGame() async {
    if (_finished) return;
    _finished = true;
    _timer?.cancel();

    final total = _questions.length;
    int stars;
    if (_correctAnswers == total) {
      stars = 3;
    } else if (_correctAnswers >= (total * 0.6).ceil()) {
      stars = 2;
    } else if (_correctAnswers > 0) {
      stars = 1;
    } else {
      stars = 0;
    }

    await DatabaseHelper.instance.insertScore(
      GameScore(
        playerName: widget.playerName,
        module: widget.module,
        gameName: 'Quiz Veloz',
        points: _points,
        stars: stars,
        dateIso: DateTime.now().toIso8601String(),
      ),
    );

    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ResultsScreen(
          gameName: 'Quiz Veloz',
          points: _points,
          stars: stars,
          onRetry: _resetGame,
        ),
      ),
    );
  }

  void _resetGame() {
    final bank = widget.module == 'Body Parts'
        ? List<_Question>.from(_bodyPartsQuestions)
        : List<_Question>.from(_irregularVerbsQuestions);
    bank.shuffle(Random());
    setState(() {
      _questions = bank;
      _currentIndex = 0;
      _points = 0;
      _correctAnswers = 0;
      _selectedOption = null;
      _finished = false;
      _answered = false;
    });
    _startQuestionTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text('Quiz Veloz - ${widget.module}'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pregunta ${_currentIndex + 1}/${_questions.length}'),
                Row(
                  children: [
                    const Icon(Icons.timer, size: 20),
                    const SizedBox(width: 4),
                    Text('$_secondsLeft s'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: _secondsLeft / _secondsPerQuestion,
              minHeight: 6,
              color: _secondsLeft <= 3 ? Colors.red : Colors.blue,
            ),
            const SizedBox(height: 24),
            Text(
              question.prompt,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Puntos: $_points', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.separated(
                itemCount: question.options.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final isSelected = _selectedOption == i;
                  final isCorrectOption = i == question.correctIndex;

                  Color? bgColor;
                  if (_answered) {
                    if (isCorrectOption) {
                      bgColor = Colors.green.withOpacity(0.3);
                    } else if (isSelected) {
                      bgColor = Colors.red.withOpacity(0.3);
                    }
                  }

                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: bgColor,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Colors.blueGrey),
                      ),
                    ),
                    onPressed: _answered ? null : () => _selectOption(i),
                    child: Text(
                      question.options[i],
                      style: const TextStyle(fontSize: 16, color: Colors.black87),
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
