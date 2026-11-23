// Pantalla que muestra los testimonios de la comunidad

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/local/datos.dart';
import '../theme/app_theme.dart';

class TestimoniosScreen extends StatelessWidget {
  const TestimoniosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Testimonios'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final panelW = constraints.maxWidth;
          final panelH = constraints.maxHeight;
          final escala = (panelW / 390 * 0.62).clamp(0.5, 0.9);

          final colorEscamas = oscuro
              ? const Color(0xFFB3EB07)
              : const Color(0xFFAEB4BE);

          return Stack(
            children: [
              // Escamas superiores
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: colorEscamas,
                      opacidad: 0.20,
                      centro: Offset(
                        -panelW * 0.02,
                        panelH * 0.38,
                      ),
                      radioX: panelW * 0.42,
                      radioY: panelH * 0.19,
                      escala: escala,
                      semilla: 0,
                    ),
                  ),
                ),
              ),

              // Escamas inferiores
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: colorEscamas,
                      opacidad: 0.20,
                      centro: Offset(
                        panelW * 1.02,
                        panelH * 0.73,
                      ),
                      radioX: panelW * 0.42,
                      radioY: panelH * 0.19,
                      escala: escala,
                      semilla: 7919,
                      giro: 0.21,
                    ),
                  ),
                ),
              ),

              // Contenido
              ListView(
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 30),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 1050,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _encabezado(context),
                          const SizedBox(height: 28),

                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Experiencias de la comunidad',
                                  style: texto.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 11,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Paleta.lima.withValues(
                                    alpha: 0.14,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${testimonios.length} ${testimonios.length == 1 ? 'historia' : 'historias'}',
                                  style: texto.labelMedium?.copyWith(
                                    color: Paleta.lima,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 15),

                          if (testimonios.isEmpty)
                            _estadoVacio(context)
                          else
                            LayoutBuilder(
                              builder: (context, innerConstraints) {
                                if (innerConstraints.maxWidth < 760) {
                                  return Column(
                                    children: testimonios.map((testimonio) {
                                      return _TarjetaTestimonio(
                                        autor: testimonio.autor,
                                        sede: testimonio.sede,
                                        texto: testimonio.texto,
                                      );
                                    }).toList(),
                                  );
                                }

                                return Wrap(
                                  spacing: 14,
                                  runSpacing: 14,
                                  children: testimonios.map((testimonio) {
                                    return SizedBox(
                                      width:
                                          (innerConstraints.maxWidth - 14) / 2,
                                      child: _TarjetaTestimonio(
                                        autor: testimonio.autor,
                                        sede: testimonio.sede,
                                        texto: testimonio.texto,
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _encabezado(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Paleta.lima.withValues(alpha: 0.20),
            Paleta.lima.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Paleta.lima.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Paleta.lima,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.forum_outlined,
              color: Paleta.marino,
              size: 26,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Tu experiencia también cuenta',
            style: texto.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Conoce las experiencias compartidas por otras personas y descubre cómo la comunidad contribuye a mejorar la información sobre las sedes.',
            style: texto.bodyMedium?.copyWith(
              color: colores.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _estadoVacio(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: colores.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colores.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.chat_bubble_outline_rounded,
            color: Paleta.lima,
            size: 38,
          ),
          const SizedBox(height: 12),
          Text(
            'Todavía no hay testimonios',
            style: texto.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Las experiencias de la comunidad aparecerán aquí.',
            style: texto.bodySmall?.copyWith(
              color: colores.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TarjetaTestimonio extends StatelessWidget {
  final String autor;
  final String sede;
  final String texto;

  const _TarjetaTestimonio({
    required this.autor,
    required this.sede,
    required this.texto,
  });

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final estilos = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: colores.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colores.outlineVariant.withValues(alpha: 0.75),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: Paleta.lima.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: Paleta.lima,
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  autor,
                  style: estilos.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const Icon(
                Icons.format_quote_rounded,
                color: Paleta.lima,
                size: 27,
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            texto,
            style: estilos.bodyMedium?.copyWith(
              height: 1.55,
            ),
          ),
          const SizedBox(height: 15),
          Divider(
            color: colores.outlineVariant.withValues(alpha: 0.7),
            height: 1,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: Paleta.lima,
                size: 17,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  sede,
                  style: estilos.labelMedium?.copyWith(
                    color: colores.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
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
          math.pow(rx / radioX, 2) +
              math.pow(ry / radioY, 2),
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

        final ondulacion = 0.08 *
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
    return oldDelegate.color != color ||  oldDelegate.opacidad != opacidad || oldDelegate.centro != centro || oldDelegate.radioX != radioX ||  oldDelegate.radioY != radioY ||
        oldDelegate.escala != escala || oldDelegate.semilla != semilla || oldDelegate.giro != giro;
  }
}
