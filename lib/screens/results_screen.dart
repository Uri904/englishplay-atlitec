import 'package:flutter/material.dart';

/// Pantalla 5 - Resultados.
/// Se muestra al terminar cualquier mini-juego, con puntos y estrellas.
class ResultsScreen extends StatelessWidget {
  final String gameName;
  final int points;
  final int stars; // 1, 2 o 3
  final VoidCallback onRetry;

  const ResultsScreen({
    super.key,
    required this.gameName,
    required this.points,
    required this.stars,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D47A1),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) {
                  final filled = i < stars;
                  return Icon(
                    filled ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 56,
                  );
                }),
              ),
              const SizedBox(height: 16),
              Icon(Icons.emoji_events, color: Colors.amberAccent, size: 80),
              const SizedBox(height: 12),
              Text(
                '$points pts',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                gameName,
                style: const TextStyle(fontSize: 18, color: Colors.white70),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop(); // cierra resultados
                      onRetry();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 14),
                    ),
                    onPressed: () {
                      // Cierra resultados y regresa a la pantalla de selección de juego
                      Navigator.of(context).pop(); // cierra resultados
                      Navigator.of(context).pop(); // regresa de la pantalla de juego
                    },
                    icon: const Icon(Icons.arrow_forward),
                    label: const Text('Siguiente'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
