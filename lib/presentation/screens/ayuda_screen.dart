import 'package:flutter/material.dart';

class AyudaScreen extends StatelessWidget {
  const AyudaScreen({super.key});

  static const _preguntas = [
    (
      '¿Qué es UbiFarma?',
      'Es una app comunitaria donde las personas reportan cómo está cada sede de entrega de medicamentos: si está llena, demorada o con faltantes.'
    ),
    (
      '¿Cómo reporto una sede?',
      'Entra a una sede, pulsa "Reportar", elige una opción y envía. Si hay faltante de medicamento o una queja, cuéntanos el detalle.'
    ),
    (
      '¿Cómo se calcula el estado de una sede?',
      'Con los reportes recientes de la comunidad. El estado se reinicia cada día para que la información no quede desactualizada.'
    ),
    (
      '¿Qué datos personales usa la app?',
      'Tu correo y tu nombre para identificar tus reportes. No pedimos ni mostramos datos clínicos ni fórmulas médicas.'
    ),
    (
      '¿Cómo cambio el tamaño de letra o el tema?',
      'En Perfil, sección Apariencia. Tus ajustes se guardan en este dispositivo.'
    ),
    (
      '¿Cómo elimino mi cuenta?',
      'En Perfil, sección Cuenta, pulsa "Eliminar cuenta". Si hace mucho no inicias sesión, la app te pedirá entrar de nuevo antes de borrarla.'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('¿Cómo funciona?')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Preguntas frecuentes', style: t.titleMedium),
          const SizedBox(height: 8),
          ..._preguntas.map((p) => Card(
                clipBehavior: Clip.antiAlias,
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  tilePadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  expandedAlignment: Alignment.centerLeft,
                  title: Text(p.$1, style: t.titleSmall),
                  children: [Text(p.$2, style: t.bodyLarge)],
                ),
              )),
          const SizedBox(height: 16),
          Center(child: Text('UbiFarma · versión 0.1.0', style: t.bodySmall)),
        ],
      ),
    );
  }
}