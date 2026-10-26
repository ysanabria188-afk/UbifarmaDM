import 'package:flutter/material.dart';

class EstadoChip extends StatelessWidget {
  final String estado;
  const EstadoChip({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final (color, icono, texto) = switch (estado) {
      'lleno' => (Colors.red.shade700, Icons.groups, 'Lleno'),
      'demorado' => (Colors.orange.shade800, Icons.schedule, 'Demorado'),
      _ => (Colors.green.shade700, Icons.check_circle, 'Normal'),
    };
    return Semantics(
      label: 'Estado de la sede: $texto',
      child: Chip(
        avatar: Icon(icono, color: Colors.white, size: 18),
        label: Text(texto, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
        side: BorderSide.none,
      ),
    );
  }
}