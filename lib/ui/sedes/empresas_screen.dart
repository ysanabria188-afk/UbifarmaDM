// Pantalla principal de seleccion de empresas farmaceuticas
// Permite acceder a las sedes disponibles de Audifarma y Cruz Verde

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import 'sedes_empresa_screen.dart';

class EmpresasScreen extends StatelessWidget {
  const EmpresasScreen({super.key});

  void _mostrarProximamente(BuildContext context, bool oscuro) {
    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final secundario = oscuro
        ? Paleta.carbonTextoSecundario
        : Paleta.textoSecundario;

    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.fromLTRB(26, 26, 26, 28),
            decoration: BoxDecoration(
              color: oscuro ? Paleta.carbonTarjeta : Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Paleta.lima.withValues(alpha: 0.75),
                width: 2.5,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo_ubifarma.png',
                  width: 54,
                  height: 54,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 14),
                Text(
                  'Â¡Pronto traeremos\nmÃ¡s sedes!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.oswald(
                    color: texto,
                    fontSize: 32,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Estamos sumando nuevos puntos de atenciÃ³n para que encuentres tu farmacia mÃ¡s cerca.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.atkinsonHyperlegible(
                    color: secundario,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final secundario = oscuro
        ? Paleta.carbonTextoSecundario
        : Paleta.textoSecundario;
    final fondo = oscuro ? Paleta.carbonFondo : Paleta.crema;

    return Scaffold(
      backgroundColor: fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ancho = constraints.maxWidth;
            final alto = constraints.maxHeight;
            final escritorio = ancho >= 900;

            final escala = (ancho / 390 * 0.62).clamp(0.5, 0.9);
            final radioX = ancho * 0.42;
            final radioY = alto * 0.19;

            return Stack(
              children: [
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _EscamasPainter(
                        color: oscuro
                            ? Paleta.escamasOscuro
                            : Paleta.escamasClaro,
                        opacidad: 0.20,
                        centro: Offset(-ancho * 0.02, alto * 0.38),
                        radioX: radioX,
                        radioY: radioY,
                        escala: escala,
                        semilla: 0,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _EscamasPainter(
                        color: oscuro
                            ? Paleta.escamasOscuro
                            : Paleta.escamasClaro,
                        opacidad: 0.20,
                        centro: Offset(ancho * 1.02, alto * 0.73),
                        radioX: radioX,
                        radioY: radioY,
                        escala: escala,
                        semilla: 7919,
                        giro: 0.21,
                      ),
                    ),
                  ),
                ),
                ListView(
                  padding: EdgeInsets.fromLTRB(
                    escritorio ? 48 : 20,
                    24,
                    escritorio ? 48 : 20,
                    110,
                  ),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1100),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Image.asset(
                                  'assets/images/logo_ubifarma.png',
                                  width: escritorio ? 64 : 52,
                                  height: escritorio ? 64 : 52,
                                  fit: BoxFit.contain,
                                ),
                                const SizedBox(width: 12),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(
                                        text: 'S',
                                        style: GoogleFonts.oswald(
                                          color: texto,
                                          fontSize: escritorio ? 54 : 46,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      TextSpan(
                                        text: 'edes',
                                        style: GoogleFonts.oswald(
                                          color: Paleta.lima,
                                          fontSize: escritorio ? 54 : 46,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: escritorio ? 28 : 18),
                            Text(
                              'Â¡Encuentra lo que necesitas!',
                              style: GoogleFonts.oswald(
                                color: texto,
                                fontSize: escritorio ? 34 : 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 650),
                              child: Text(
                                'Consulta las sedes disponibles y conoce su estado antes de visitarlas.',
                                style: GoogleFonts.atkinsonHyperlegible(
                                  color: secundario,
                                  fontSize: escritorio ? 17 : 14,
                                  height: 1.5,
                                ),
                              ),
                            ),
                            SizedBox(height: escritorio ? 38 : 28),
                            if (escritorio)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _EmpresaCard(
                                      clave: 'audifarma',
                                      nombre: 'Sedes Audifarma',
                                      nombreEmpresa: 'Audifarma',
                                    ),
                                  ),
                                  const SizedBox(width: 24),
                                  Expanded(
                                    child: _EmpresaCard(
                                      clave: 'cruzverde',
                                      nombre: 'Sedes Cruz Verde',
                                      nombreEmpresa: 'Cruz Verde',
                                    ),
                                  ),
                                ],
                              )
                            else
                              Column(
                                children: [
                                  const _EmpresaCard(
                                    clave: 'audifarma',
                                    nombre: 'Sedes Audifarma',
                                    nombreEmpresa: 'Audifarma',
                                  ),
                                  const SizedBox(height: 16),
                                  const _EmpresaCard(
                                    clave: 'cruzverde',
                                    nombre: 'Sedes Cruz Verde',
                                    nombreEmpresa: 'Cruz Verde',
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: escritorio ? 48 : 20,
                  bottom: 20,
                  child: Semantics(
                    button: true,
                    label: 'MÃ¡s sedes prÃ³ximamente',
                    child: Material(
                      color: Paleta.lima,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _mostrarProximamente(context, oscuro),
                        child: SizedBox(
                          width: escritorio ? 64 : 58,
                          height: escritorio ? 64 : 58,
                          child: Icon(
                            Icons.add_rounded,
                            color: Paleta.marino,
                            size: escritorio ? 44 : 40,
                          ),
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

class _EmpresaCard extends StatelessWidget {
  final String clave;
  final String nombre;
  final String nombreEmpresa;

  const _EmpresaCard({
    required this.clave,
    required this.nombre,
    required this.nombreEmpresa,
  });

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final borde = oscuro
        ? Paleta.carbonLinea
        : Paleta.marino.withValues(alpha: 0.12);

    return Semantics(
      button: true,
      label: 'Ver sedes de $nombreEmpresa',
      excludeSemantics: true,
      child: Material(
        color: oscuro ? Paleta.carbonTarjeta : Colors.white,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SedesEmpresaScreen(
                empresa: clave,
                nombreEmpresa: nombreEmpresa,
              ),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borde),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.storefront_outlined,
                  color: Paleta.lima,
                  size: 62,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nombre.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.oswald(
                      color: texto,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Paleta.lima,
                  size: 40,
                ),
              ],
            ),
          ),
        ),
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
