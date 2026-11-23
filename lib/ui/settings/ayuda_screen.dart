// Pantalla de ayuda
// Presenta respuestas a preguntas frecuentes sobre el funcionamiento de la app, los reportes, la cuenta y las opciones de apariencia

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class AyudaScreen extends StatelessWidget {
  const AyudaScreen({super.key});

  static const _preguntas = [
    (
      '¿Qué es UbiFarma?',
      'Es una app comunitaria donde las personas reportan cómo está cada sede de entrega de medicamentos: si está llena, demorada o con faltantes.',
    ),
    (
      '¿Cómo reporto una sede?',
      'Entra a una sede, pulsa "Reportar", elige una opción y envía. Si hay faltante de medicamento o una queja, cuéntanos el detalle.',
    ),
    (
      '¿Cómo se calcula el estado de una sede?',
      'Con los reportes recientes de la comunidad. El estado se reinicia cada día para que la información no quede desactualizada.',
    ),
    (
      '¿Qué datos personales usa la app?',
      'Tu correo y tu nombre para identificar tus reportes. No pedimos ni mostramos datos clínicos ni fórmulas médicas.',
    ),
    (
      '¿Cómo cambio el tamaño de letra o el tema?',
      'En Perfil, sección Apariencia. Tus ajustes se guardan en este dispositivo.',
    ),
    (
      '¿Cómo elimino mi cuenta?',
      'En Perfil, sección Cuenta, pulsa "Eliminar cuenta". Si hace mucho no inicias sesión, la app te pedirá entrar de nuevo antes de borrarla.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = theme.textTheme;
    final c = theme.colorScheme;
    final oscuro = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: const Text('¿Cómo funciona?'),
        backgroundColor: c.surface.withValues(alpha: 0.94),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final escritorio = ancho >= 900;
          final panelW = ancho;
          const panelH = 390.0;

          return Stack(
            children: [
              // Escamas decorativas en toda la zona superior.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: panelH,
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _EscamasPainter(
                            color: Paleta.lima,
                            opacidad: 0.20,
                            centro: Offset(
                              panelW * -0.02,
                              panelH * 0.38,
                            ),
                            radioX: panelW * 0.42,
                            radioY: panelH * 0.19,
                            escala: (panelW / 390 * 0.62)
                                .clamp(0.5, 0.9)
                                .toDouble(),
                            semilla: 0,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _EscamasPainter(
                            color: Paleta.lima,
                            opacidad: 0.20,
                            centro: Offset(
                              panelW * 1.02,
                              panelH * 0.73,
                            ),
                            radioX: panelW * 0.42,
                            radioY: panelH * 0.19,
                            escala: (panelW / 390 * 0.62)
                                .clamp(0.5, 0.9)
                                .toDouble(),
                            semilla: 7919,
                            giro: 0.21,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1050),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      escritorio ? 30 : 18,
                      25,
                      escritorio ? 30 : 18,
                      35,
                    ),
                    children: [
                      // Presentación.
                      Container(
                        padding: EdgeInsets.all(escritorio ? 28 : 21),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Paleta.lima.withValues(
                                alpha: oscuro ? 0.16 : 0.20,
                              ),
                              Paleta.lima.withValues(
                                alpha: oscuro ? 0.07 : 0.06,
                              ),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(23),
                          border: Border.all(
                            color: Paleta.lima.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 54,
                              height: 54,
                              decoration: BoxDecoration(
                                color: Paleta.lima.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(17),
                              ),
                              child: const Icon(
                                Icons.support_agent_rounded,
                                color: Paleta.lima,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 19),
                            Text(
                              'Estamos aquí para ayudarte',
                              style: t.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: c.onSurface,
                              ),
                            ),
                            const SizedBox(height: 9),
                            ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: 720,
                              ),
                              child: Text(
                                'Encuentra respuestas sobre el funcionamiento de UbiFarma, los reportes y las opciones de tu cuenta.',
                                style: t.bodyLarge?.copyWith(
                                  color: c.onSurfaceVariant,
                                  height: 1.55,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Encabezado de preguntas.
                      Row(
                        children: [
                          Container(
                            width: 39,
                            height: 39,
                            decoration: BoxDecoration(
                              color: Paleta.lima.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.quiz_outlined,
                              color: Paleta.lima,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Preguntas frecuentes',
                            style: t.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: c.onSurface,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Preguntas desplegables.
                      ..._preguntas.asMap().entries.map((entry) {
                        final indice = entry.key;
                        final pregunta = entry.value;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: oscuro
                                  ? Paleta.carbonTarjeta
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(19),
                              border: Border.all(
                                color: oscuro
                                    ? Paleta.carbonLinea
                                    : c.outlineVariant.withValues(
                                        alpha: 0.65,
                                      ),
                              ),
                            ),
                            child: Theme(
                              data: theme.copyWith(
                                dividerColor: Colors.transparent,
                              ),
                              child: ExpansionTile(
                                key: PageStorageKey('ayuda_$indice'),
                                tilePadding: const EdgeInsets.symmetric(
                                  horizontal: 19,
                                  vertical: 8,
                                ),
                                childrenPadding: const EdgeInsets.fromLTRB(
                                  19,
                                  0,
                                  19,
                                  21,
                                ),
                                expandedAlignment: Alignment.centerLeft,
                                leading: Container(
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: Paleta.lima.withValues(
                                      alpha: 0.13,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${indice + 1}',
                                    style: t.labelLarge?.copyWith(
                                      color: oscuro
                                          ? Paleta.lima
                                          : Paleta.marino,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  pregunta.$1,
                                  style: t.titleSmall?.copyWith(
                                    color: c.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                iconColor: Paleta.lima,
                                collapsedIconColor: c.onSurfaceVariant,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: const EdgeInsets.only(left: 14),
                                      decoration: BoxDecoration(
                                        border: Border(
                                          left: BorderSide(
                                            color: Paleta.lima.withValues(
                                              alpha: 0.8,
                                            ),
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        pregunta.$2,
                                        style: t.bodyMedium?.copyWith(
                                          color: c.onSurfaceVariant,
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),

                      const SizedBox(height: 25),

                      // Pie de pantalla.
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.local_pharmacy_outlined,
                              color: Paleta.lima.withValues(alpha: 0.85),
                              size: 27,
                            ),
                            const SizedBox(height: 9),
                            Text(
                              'UbiFarma · versión 0.1.0',
                              style: t.bodySmall?.copyWith(
                                color: c.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Información clara, comunidad informada.',
                              style: t.bodySmall?.copyWith(
                                color: c.onSurfaceVariant.withValues(
                                  alpha: 0.75,
                                ),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

//escamas

class _EscamasPainter extends CustomPainter {
  final Color color;
  final double opacidad;
  final Offset centro;
  final double radioX;
  final double radioY;
  final double escala;
  final int semilla;
  final double giro;

  const _EscamasPainter({
    required this.color,
    required this.centro,
    required this.radioX,
    required this.radioY,
    required this.escala,
    this.opacidad = 1.0,
    this.semilla = 0,
    this.giro = -0.21,
  });

  double _random(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paso = 20 * escala;
    final cosG = math.cos(giro);
    final sinG = math.sin(giro);

    final n = (math.max(radioX, radioY) * 1.3 / paso).ceil();
    final camino = ui.Path();

    for (int j = -n; j <= n; j++) {
      for (int i = -n; i <= n; i++) {
        final seed = (j + n) * 1000 + (i + n) + semilla;

        final x = i * paso;
        final y = j * paso;
        final rx = x * cosG - y * sinG;
        final ry = x * sinG + y * cosG;

        final t0 = math.sqrt(
          math.pow(rx / radioX, 2) + math.pow(ry / radioY, 2),
        );

        final factor = 0.70 + 0.30 * t0.clamp(0.0, 1.2);
        var px = rx * factor;
        var py = ry * factor;

        final desorden =
            paso * (0.30 + 0.15 * (1 - t0.clamp(0.0, 1.0)));

        px += (_random(seed + 5) - 0.5) * desorden;
        py += (_random(seed + 9) - 0.5) * desorden;

        final dx = px / radioX;
        final dy = py / radioY;

        final ondulacion =
            0.08 *
            math.sin(dx * 5.1 + 1.3) *
            math.sin(dy * 4.3 + 0.4);

        final t = math.sqrt(dx * dx + dy * dy) + ondulacion;

        if (t >= 1) continue;

        var rad = 10.5 * escala * (1 - math.pow(t, 1.9));
        rad *= 0.7 + _random(seed + 21) * 0.6;

        if (rad < 1.0 * escala) continue;

        final centroPunto = Offset(
          centro.dx + px,
          centro.dy + py,
        );

        if (centroPunto.dx < -20 ||
            centroPunto.dx > size.width + 20 ||
            centroPunto.dy < -20 ||
            centroPunto.dy > size.height + 20) {
          continue;
        }

        final lados = rad < 4.8 * escala ? 4 : 7;

        final giroPunto = lados == 4
            ? 0.3 + _random(seed + 33) * 0.5
            : _random(seed + 33) * 0.8;

        for (int lado = 0; lado < lados; lado++) {
          final angulo = giroPunto + lado * math.pi * 2 / lados;

          final irregularidad = lados == 4
              ? 1.0
              : 0.74 + _random(seed * 53 + lado) * 0.40;

          final punto = Offset(
            centroPunto.dx +
                math.cos(angulo) * rad * irregularidad,
            centroPunto.dy +
                math.sin(angulo) * rad * irregularidad,
          );

          if (lado == 0) {
            camino.moveTo(punto.dx, punto.dy);
          } else {
            camino.lineTo(punto.dx, punto.dy);
          }
        }

        camino.close();
      }
    }

    canvas.drawPath(
      camino,
      Paint()
        ..color = color.withValues(alpha: opacidad)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _EscamasPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.opacidad != opacidad || oldDelegate.centro != centro || oldDelegate.radioX != radioX ||
        oldDelegate.radioY != radioY || oldDelegate.escala != escala || oldDelegate.semilla != semilla || oldDelegate.giro != giro;
  }
}
