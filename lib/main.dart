import 'package:flutter/material.dart';
import 'screens/bienvenida_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const UbiFarmaApp());

class UbiFarmaApp extends StatelessWidget {
  const UbiFarmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modoTema,
      builder: (context, modo, child) => MaterialApp(
        title: 'UbiFarma',
        debugShowCheckedModeBanner: false,
        theme: construirTema(Brightness.light),
        darkTheme: construirTema(Brightness.dark),
        themeMode: modo,
        home: const BienvenidaScreen(),
      ),
    );
  }
}