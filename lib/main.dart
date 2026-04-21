import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'info_screen.dart';

void main() {
  runApp(const EscuelaSeguaApp());
}

class EscuelaSeguaApp extends StatelessWidget {
  const EscuelaSeguaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Escuela Segura',
      debugShowCheckedModeBanner: false,
      theme: EscuelaSeguraTheme.build(),
      home: const InfoScreen(),
    );
  }
}
