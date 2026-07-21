
import 'package:flutter/material.dart';
import 'screens/name_entry_screen.dart';

void main() {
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
