// Widget reutilizable que muestra el estado actual de una sede
// Identifica visualmente si se encuentra normal, llena, demorada o cerrada, utilizando colores e iconos para facilitar su reconocimiento

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class EstadoChip extends StatelessWidget {
  final String estado;
  const EstadoChip({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    final (fondo, frente, icono, texto) = switch (estado) {
      'lleno' => (Paleta.rojo, Paleta.crema, Icons.groups, 'Lleno'),
      'demorado' => (Paleta.ambar, Paleta.marino, Icons.schedule, 'Demorado'),
      'cerrado' => (
        oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.10),
        oscuro ? Paleta.carbonTexto : Paleta.marino,
        Icons.lock_outline_rounded,
        'Cerrado',
      ),
      _ => (Paleta.lima, Paleta.marino, Icons.check_circle, 'Normal'),
    };

    // Pastilla compacta como la etiqueta "Estado" de las tarjetas del PDF.
    return Semantics(
      label: 'Estado de la sede: $texto',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: frente.withValues(alpha: 0.85), width: 1.2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, color: frente, size: 16),
            const SizedBox(width: 5),
            Text(
              texto,
              style: GoogleFonts.oswald(
                color: frente,
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
