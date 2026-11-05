import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class EstadoChip extends StatelessWidget {
  final String estado;
  const EstadoChip({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final (fondo, frente, icono, texto) = switch (estado) {
      'lleno' => (Paleta.rojo, Paleta.crema, Icons.groups, 'Lleno'),
      'demorado' => (Paleta.ambar, Paleta.marino, Icons.schedule, 'Demorado'),
      _ => (Paleta.lima, Paleta.marino, Icons.check_circle, 'Normal'),
    };
    return Semantics(
      label: 'Estado de la sede: $texto',
      excludeSemantics: true,
      child: Chip(
        avatar: Icon(icono, color: frente, size: 20),
        label: Text(texto,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: frente)),
        backgroundColor: fondo,
        side: BorderSide(color: frente, width: 1.5),
      ),
    );
  }
}