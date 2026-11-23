// Pantalla de bienvenida
// Presenta las principales funcionalidades de la aplicación y permite al usuario acceder a la pantalla de inicio de sesion
// Se adapta a dispositivos moviles y escritorio, y admite los temas claro y oscuro
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import 'login_screen.dart';

class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final ancho = MediaQuery.of(context).size.width;

    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final secundario = oscuro
        ? Paleta.carbonTextoSecundario
        : Paleta.textoSecundario;

    final escritorio = ancho >= 900;

    return Scaffold(
      backgroundColor: oscuro ? Paleta.carbonFondo : Paleta.crema,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final anchoContenido = math.min(
              constraints.maxWidth - 48,
              escritorio ? 900.0 : 680.0,
            );

            return Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: escritorio ? 390 : 300,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _EscamasPainter(
                        color: oscuro
                            ? Paleta.escamasOscuro
                            : Paleta.escamasClaro,
                        opacidad: 0.20,
                        tamanoPunto: escritorio ? 1.0 : 1.55,
                      ),
                      size: Size(constraints.maxWidth, escritorio ? 390 : 300),
                    ),
                  ),
                ),
                SizedBox.expand(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: SizedBox(
                        width: anchoContenido,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(height: escritorio ? 20 : 8),
                            Image.asset(
                              'assets/images/logo_ubifarma.png',
                              width: escritorio ? 190 : 150,
                              height: escritorio ? 190 : 150,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 8),
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Ubi',
                                    style: GoogleFonts.oswald(
                                      color: Paleta.lima,
                                      fontSize: escritorio ? 48 : 39,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'farma',
                                    style: GoogleFonts.oswald(
                                      color: texto,
                                      fontSize: escritorio ? 48 : 39,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: escritorio ? 26 : 18),
                            Text(
                              '¡Bienvenido a UbiFarma!',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.oswald(
                                color: texto,
                                fontSize: escritorio ? 46 : 34,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Conoce cómo está tu sede antes de salir de casa.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.atkinsonHyperlegible(
                                color: secundario,
                                fontSize: escritorio ? 23 : 18,
                              ),
                            ),
                            SizedBox(height: escritorio ? 34 : 24),
                            _Beneficio(
                              icono: Icons.access_time_rounded,
                              texto: 'Consulta el estado de la atención y los tiempos de espera en cada sede.',
                              oscuro: oscuro,
                              escritorio: escritorio,
                            ),
                            SizedBox(height: escritorio ? 16 : 12),
                            _Beneficio(
                              icono: Icons.medication_outlined,
                              texto: 'Verifica qué medicamentos están disponibles y cuáles presentan faltantes.',
                              oscuro: oscuro,
                              escritorio: escritorio,
                            ),
                            SizedBox(height: escritorio ? 16 : 12),
                            _Beneficio(
                              icono: Icons.groups_outlined,
                              texto: 'Comparte tu experiencia y contribuye a mejorar la atención de la comunidad.',
                              oscuro: oscuro,
                              escritorio: escritorio,
                            ),
                            SizedBox(height: escritorio ? 32 : 24),
                            SizedBox(
                              width: escritorio ? 360 : 300,
                              height: escritorio ? 66 : 56,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFB3EB07),
                                      Color(0xFF8DBF05),
                                      Color(0xFF263409),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const LoginScreen(),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    foregroundColor: Paleta.marino,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  child: Text(
                                    'Comienza',
                                    style: GoogleFonts.oswald(
                                      fontSize: escritorio ? 25 : 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: escritorio ? 20 : 12),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Beneficio extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool oscuro;
  final bool escritorio;

  const _Beneficio({
    required this.icono,
    required this.texto,
    required this.oscuro,
    required this.escritorio,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: escritorio ? 24 : 18,
        vertical: escritorio ? 18 : 14,
      ),
      decoration: BoxDecoration(
        color: oscuro
            ? Paleta.carbonTarjeta
            : Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: oscuro
              ? Paleta.carbonLinea
              : Paleta.marino.withValues(alpha: 0.10),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: escritorio ? 54 : 46,
            height: escritorio ? 54 : 46,
            decoration: BoxDecoration(
              color: Paleta.lima.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icono,
              color: oscuro ? Paleta.lima : Paleta.marino,
              size: escritorio ? 28 : 24,
            ),
          ),
          SizedBox(width: escritorio ? 20 : 15),
          Expanded(
            child: Text(
              texto,
              style: GoogleFonts.atkinsonHyperlegible(
                color: oscuro ? Paleta.carbonTexto : Paleta.marino,
                fontSize: escritorio ? 18 : 15,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EscamasPainter extends CustomPainter {
  final Color color;
  final double opacidad;
  final double tamanoPunto;

  const _EscamasPainter({
    required this.color,
    this.opacidad = 1.0,
    this.tamanoPunto = 1.0,
  });

  double _random(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width * 0.45, size.height * -0.02);
    final radioX = size.width * 0.85;
    final radioY = size.height * 1.0;

    final escala = math.min(size.width, size.height) / 560 * tamanoPunto;

    final paso = 23 * escala;
    const giroReticula = -0.21;
    final cosG = math.cos(giroReticula);
    final sinG = math.sin(giroReticula);

    final n = (math.max(radioX, radioY) * 1.3 / paso).ceil();
    final camino = Path();

    for (int j = -n; j <= n; j++) {
      for (int i = -n; i <= n; i++) {
        final seed = (j + n) * 1000 + (i + n);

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
        rad *= 0.75 + _random(seed + 21) * 0.5;
        if (rad < 1.0 * escala) continue;

        final centroPunto = Offset(centro.dx + px, centro.dy + py);

        if (centroPunto.dx < -20 ||
            centroPunto.dx > size.width + 20 ||
            centroPunto.dy < -20 ||
            centroPunto.dy > size.height + 20) {
          continue;
        }

        final lados = rad < 4.8 * escala ? 4 : 7;
        final giro = lados == 4
            ? 0.3 + _random(seed + 33) * 0.5
            : _random(seed + 33) * 0.8;

        for (int lado = 0; lado < lados; lado++) {
          final angulo = giro + lado * math.pi * 2 / lados;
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
        oldDelegate.tamanoPunto != tamanoPunto;
  }
}
