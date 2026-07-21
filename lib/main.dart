import 'package:flutter/material.dart';
import 'screens/name_entry_screen.dart';
import 'services/audio_service.dart';

Future<void> main() async {
  // Necesario porque vamos a usar 'await' antes de runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // Precarga los sonidos UNA sola vez al abrir la app, para que
  // no se sientan atrasados en el primer tap/match/etc.
  await AudioService.instance.init();

  runApp(const EnglishPlayApp());
}

class EnglishPlayApp extends StatelessWidget {
  const EnglishPlayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EnglishPlay',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const NameEntryScreen(),
    );
  }
}
