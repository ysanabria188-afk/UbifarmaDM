import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tema elegido; vive en la capa de datos junto al resto de ajustes.
final ValueNotifier<ThemeMode> modoTema = ValueNotifier(ThemeMode.system);
final ValueNotifier<double> escalaTexto = ValueNotifier(1.0);
final ValueNotifier<bool> textoNegrita = ValueNotifier(false);
final ValueNotifier<bool> reducirAnimaciones = ValueNotifier(false);
final ValueNotifier<bool> vibracion = ValueNotifier(true);

class Ajustes {
  static const _kTema = 'tema';
  static const _kEscala = 'escala_texto';
  static const _kNegrita = 'texto_negrita';
  static const _kAnim = 'reducir_animaciones';
  static const _kVibracion = 'vibracion';

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      modoTema.value = switch (p.getString(_kTema)) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };
      escalaTexto.value = p.getDouble(_kEscala) ?? 1.0;
      textoNegrita.value = p.getBool(_kNegrita) ?? false;
      reducirAnimaciones.value = p.getBool(_kAnim) ?? false;
      vibracion.value = p.getBool(_kVibracion) ?? true;
    } catch (_) {
      // Si falla la lectura, se usan los valores por defecto.
    }
  }

  static Future<void> guardarTema(ThemeMode modo) async {
    modoTema.value = modo;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_kTema, modo.name);
    } catch (_) {}
  }

  static Future<void> guardarEscala(double valor) async {
    escalaTexto.value = valor;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setDouble(_kEscala, valor);
    } catch (_) {}
  }

  static Future<void> guardarNegrita(bool valor) async {
    textoNegrita.value = valor;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kNegrita, valor);
    } catch (_) {}
  }

  static Future<void> guardarAnimaciones(bool valor) async {
    reducirAnimaciones.value = valor;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kAnim, valor);
    } catch (_) {}
  }

  static Future<void> guardarVibracion(bool valor) async {
    vibracion.value = valor;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(_kVibracion, valor);
    } catch (_) {}
  }

  static Future<void> restablecer() async {
    modoTema.value = ThemeMode.system;
    escalaTexto.value = 1.0;
    textoNegrita.value = false;
    reducirAnimaciones.value = false;
    vibracion.value = true;
    try {
      final p = await SharedPreferences.getInstance();
      await p.remove(_kTema);
      await p.remove(_kEscala);
      await p.remove(_kNegrita);
      await p.remove(_kAnim);
      await p.remove(_kVibracion);
    } catch (_) {}
  }

  /// Vibración suave; respeta el ajuste del usuario.
  static void vibrar() {
    if (vibracion.value) HapticFeedback.mediumImpact();
  }
}
