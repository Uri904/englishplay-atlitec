import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import 'module_selection_screen.dart';

/// Pantalla 1 - Bienvenida.
/// Pide el nombre del alumno antes de jugar y lo guarda en SQLite,
/// tal como se describe en el flujo del usuario de la propuesta.
class NameEntryScreen extends StatefulWidget {
  const NameEntryScreen({super.key});

  @override
  State<NameEntryScreen> createState() => _NameEntryScreenState();
}

class _NameEntryScreenState extends State<NameEntryScreen> {
  final TextEditingController _nameController = TextEditingController();
  String? _errorText;
  bool _saving = false;

  Future<void> _startGame() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      setState(() => _errorText = 'Por favor escribe tu nombre');
      return;
    }
    if (name.length > 20) {
      setState(() => _errorText = 'Máximo 20 caracteres');
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    await DatabaseHelper.instance.upsertPlayer(name);

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ModuleSelectionScreen(playerName: name),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1565C0),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'EnglishPlay',
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: _nameController,
                  textAlign: TextAlign.center,
                  maxLength: 20,
                  style: const TextStyle(fontSize: 18),
                  decoration: InputDecoration(
                    hintText: 'Ingresa tu nombre...',
                    filled: true,
                    fillColor: Colors.white,
                    counterText: '',
                    errorText: _errorText,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: (_) => _startGame(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _startGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Start',
                            style: TextStyle(fontSize: 20, color: Colors.white),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
