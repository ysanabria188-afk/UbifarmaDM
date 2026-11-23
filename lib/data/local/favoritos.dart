import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Claves de las sedes que la persona marcó como favoritas.
final ValueNotifier<Set<String>> favoritas = ValueNotifier(<String>{});

class Favoritos {
  static const _k = 'sedes_favoritas';

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      favoritas.value = (p.getStringList(_k) ?? <String>[]).toSet();
    } catch (_) {
      // Si falla la lectura, se empieza sin favoritas.
    }
  }

  static Future<void> alternar(String clave) async {
    final nuevo = {...favoritas.value};
    if (!nuevo.remove(clave)) nuevo.add(clave);
    favoritas.value = nuevo;
    try {
      final p = await SharedPreferences.getInstance();
      await p.setStringList(_k, nuevo.toList());
    } catch (_) {}
  }
}
