import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() => runApp(const UbiFarmaApp());

class UbiFarmaApp extends StatelessWidget {
  const UbiFarmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UbiFarma',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const LoginScreen(),
    );
  }
}