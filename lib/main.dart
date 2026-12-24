import 'package:flutter/material.dart';

void main() => runApp(const MDApp());

class MDApp extends StatelessWidget {
  const MDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MD MESSENGER',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const Scaffold(
        body: Center(
          child: Text(
            'MD MESSENGER\n'
            'BIN YAHYA TECH',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28),
          ),
        ),
      ),
    );
  }
}
