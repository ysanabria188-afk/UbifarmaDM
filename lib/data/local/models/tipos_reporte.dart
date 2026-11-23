import 'package:flutter/material.dart';

const tiposReporte = [
  ('normal', 'Todo normal', Icons.check_circle),
  ('demorado', 'Demorado', Icons.schedule),
  ('lleno', 'Sede llena', Icons.groups),
  ('falta_medicamento', 'Falta medicamento', Icons.medication),
  ('queja', 'Queja', Icons.report),
];

String etiquetaTipo(String clave) {
  for (final t in tiposReporte) {
    if (t.$1 == clave) return t.$2;
  }
  return clave;
}

IconData iconoTipo(String clave) {
  for (final t in tiposReporte) {
    if (t.$1 == clave) return t.$3;
  }
  return Icons.help_outline;
}
