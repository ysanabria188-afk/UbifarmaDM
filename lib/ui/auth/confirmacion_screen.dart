// Pantalla que confirma el envio exitoso de un reporte
// Muestra un mensaje de agradecimiento, la sede reportada y permite regresar a la pantalla de información de la sede
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/local/datos.dart';
import '../theme/app_theme.dart';

class ConfirmacionScreen extends StatelessWidget {
  final Sede sede;

  const ConfirmacionScreen({super.key, required this.sede});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    final fondo = oscuro ? Paleta.carbonFondo : Paleta.crema;
    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final secundario = oscuro
        ? Paleta.carbonTextoSecundario
        : Paleta.textoSecundario;
    final tarjeta = oscuro ? Paleta.carbonTarjeta : Colors.white;
    final linea = oscuro
        ? Paleta.carbonLinea
        : Paleta.marino.withValues(alpha: 0.12);

    final colorEscamas = oscuro ? Paleta.escamasOscuro : Paleta.escamasClaro;

    final colorAcento = oscuro ? Paleta.lima : Paleta.marino;

    return Scaffold(
      backgroundColor: fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // En PC se muestra el mismo diseño del celular, centrado.
            final escritorio = constraints.maxWidth >= 700;
            final panelW = math.min(constraints.maxWidth, 480.0);
            final panelH = escritorio
                ? math.max(constraints.maxHeight - 32, 400.0)
                : constraints.maxHeight;

            final escala = (panelW / 390 * 0.62).clamp(0.5, 0.9);
            final radioX = panelW * 0.42;
            final radioY = panelH * 0.19;

            return Center(
              child: Container(
                width: panelW,
                height: panelH,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: fondo,
                  borderRadius: BorderRadius.circular(escritorio ? 28 : 0),
                  border: escritorio ? Border.all(color: linea) : null,
                ),
                child: Stack(
                  children: [
                    // Primera agrupación de escamas.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _EscamasPainter(
                            color: colorEscamas,
                            opacidad: 0.20,
                            centro: Offset(-panelW * 0.02, panelH * 0.38),
                            radioX: radioX,
                            radioY: radioY,
                            escala: escala,
                            semilla: 0,
                          ),
                        ),
                      ),
                    ),

                    // Segunda agrupación de escamas.
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _EscamasPainter(
                            color: colorEscamas,
                            opacidad: 0.20,
                            centro: Offset(panelW * 1.02, panelH * 0.73),
                            radioX: radioX,
                            radioY: radioY,
                            escala: escala,
                            semilla: 7919,
                            giro: 0.21,
                          ),
                        ),
                      ),
                    ),

                    Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Icono principal de confirmación.
                            Container(
                              width: 176,
                              height: 176,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colorEscamas.withValues(
                                  alpha: oscuro ? 0.10 : 0.16,
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 124,
                                  height: 124,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colorEscamas,
                                    border: Border.all(
                                      color: colorEscamas.withValues(
                                        alpha: 0.35,
                                      ),
                                      width: 7,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colorEscamas.withValues(
                                          alpha: 0.20,
                                        ),
                                        blurRadius: 28,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 72,
                                    color: oscuro
                                        ? Paleta.marino
                                        : Paleta.marino,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 30),

                            Semantics(
                              header: true,
                              liveRegion: true,
                              child: Text(
                                '¡Gracias por reportar!',
                                textAlign: TextAlign.center,
                                style: GoogleFonts.oswald(
                                  color: texto,
                                  fontSize: 38,
                                  height: 1.15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            Text(
                              'Tu aporte ayuda a que otras personas puedan tomar mejores decisiones antes de visitar una sede.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.atkinsonHyperlegible(
                                color: secundario,
                                fontSize: 16,
                                height: 1.55,
                              ),
                            ),

                            const SizedBox(height: 28),

                            // Información de la sede reportada.
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: tarjeta,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: colorEscamas.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: colorEscamas.withValues(
                                        alpha: 0.18,
                                      ),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Icon(
                                      Icons.storefront_outlined,
                                      color: colorAcento,
                                      size: 28,
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Reporte enviado para',
                                          style:
                                              GoogleFonts.atkinsonHyperlegible(
                                                color: secundario,
                                                fontSize: 13,
                                              ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          sede.nombre,
                                          style: GoogleFonts.oswald(
                                            color: texto,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: colorAcento,
                                    size: 26,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 30),

                            // Botón para regresar a la sede.
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFB3EB07),
                                      Color(0xFF8DBF05),
                                      Color(0xFF263409),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Tu reporte ya aparece en el hilo de la sede',
                                        ),
                                      ),
                                    );
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Paleta.marino,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                  ),
                                  icon: const Icon(Icons.arrow_back_rounded),
                                  label: Text(
                                    'Volver a la sede',
                                    style: GoogleFonts.oswald(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            Text(
                              'Gracias por contribuir con tu comunidad',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.atkinsonHyperlegible(
                                color: secundario,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Mismas escamas del resto de pantallas, con centro y radios libres para
/// colocarlas en los laterales.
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
    final camino = Path();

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

        final desorden = paso * (0.30 + 0.15 * (1 - t0.clamp(0.0, 1.0)));
        px += (_random(seed + 5) - 0.5) * desorden;
        py += (_random(seed + 9) - 0.5) * desorden;

        final dx = px / radioX;
        final dy = py / radioY;

        final ondulacion =
            0.08 * math.sin(dx * 5.1 + 1.3) * math.sin(dy * 4.3 + 0.4);

        final t = math.sqrt(dx * dx + dy * dy) + ondulacion;

        if (t >= 1) continue;

        var rad = 10.5 * escala * (1 - math.pow(t, 1.9));
        rad *= 0.7 + _random(seed + 21) * 0.6;

        if (rad < 1.0 * escala) continue;

        final centroPunto = Offset(centro.dx + px, centro.dy + py);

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
            centroPunto.dx + math.cos(angulo) * rad * irregularidad,
            centroPunto.dy + math.sin(angulo) * rad * irregularidad,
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
    return oldDelegate.color != color ||
        oldDelegate.opacidad != opacidad ||
        oldDelegate.centro != centro ||
        oldDelegate.radioX != radioX ||
        oldDelegate.radioY != radioY ||
        oldDelegate.escala != escala ||
        oldDelegate.semilla != semilla ||
        oldDelegate.giro != giro;
  }
}
