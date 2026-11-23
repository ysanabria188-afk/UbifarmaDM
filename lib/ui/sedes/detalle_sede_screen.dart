// Pantalla que muestra la informacion detallada de una sede
// Presenta su estado actual, direccion, horario y empresa gestora y el historial de reportes registrados
// Permite consultar los reportes y enviar uno nuevo

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/local/datos.dart';
import '../components/estado_chip.dart';
import '../reportes/nuevo_reporte_screen.dart';
import '../theme/app_theme.dart';

class DetalleSedeScreen extends StatefulWidget {
  final Sede sede;

  const DetalleSedeScreen({super.key, required this.sede});

  @override
  State<DetalleSedeScreen> createState() => _DetalleSedeScreenState();
}

class _DetalleSedeScreenState extends State<DetalleSedeScreen> {
  bool get _oscuro => Theme.of(context).brightness == Brightness.dark;

  Color get _fondo => _oscuro ? Paleta.carbonFondo : Paleta.crema;

  Color get _texto => _oscuro ? Paleta.carbonTexto : Paleta.marino;

  Color get _secundario =>
      _oscuro ? Paleta.carbonTextoSecundario : Paleta.textoSecundario;

  Color get _tarjeta => _oscuro ? Paleta.carbonTarjeta : Colors.white;

  Color get _linea =>
      _oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.12);

  IconData _icono(String t) => switch (t) {
    'falta_medicamento' => Icons.medication_outlined,
    'queja' => Icons.report_outlined,
    'lleno' => Icons.groups_outlined,
    'demorado' => Icons.schedule_rounded,
    _ => Icons.check_circle_outline_rounded,
  };

  String _titulo(String t) => switch (t) {
    'falta_medicamento' => 'Falta de medicamento',
    'queja' => 'Queja',
    'lleno' => 'Sede llena',
    'demorado' => 'Demorado',
    _ => 'Todo normal',
  };

  Widget _dato(
    BuildContext context,
    IconData icono,
    String etiqueta,
    String texto,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Paleta.lima.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icono, color: Paleta.lima, size: 21),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiqueta,
                  style: TextStyle(
                    color: _secundario,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  texto,
                  style: TextStyle(
                    color: _texto,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _encabezadoReportes(int cantidad) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Paleta.lima.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(Icons.forum_outlined, color: Paleta.lima, size: 23),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hilo de reportes',
                style: TextStyle(
                  color: _texto,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$cantidad ${cantidad == 1 ? 'reporte registrado' : 'reportes registrados'}',
                style: TextStyle(color: _secundario, fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _reporte(dynamic r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _linea),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Paleta.lima.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_icono(r.tipo), color: Paleta.lima, size: 23),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _titulo(r.tipo),
                  style: TextStyle(
                    color: _texto,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (r.detalle.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    r.detalle,
                    style: TextStyle(color: _texto, fontSize: 14, height: 1.5),
                  ),
                ],
                if (r.esperaMin > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 15,
                        color: _secundario,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Espera: ${r.esperaMin} min',
                        style: TextStyle(color: _secundario, fontSize: 13),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  hace(r.fecha),
                  style: TextStyle(
                    color: _secundario,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contenido(Sede s, List reportes) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final ancho = constraints.maxWidth > 1100 ? 1050.0 : 900.0;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: ancho),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _tarjeta,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: _linea),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          Text(
                            'Estado actual',
                            style: TextStyle(
                              color: _texto,
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          EstadoChip(estado: s.estado),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'InformaciÃ³n de esta sede',
                        style: TextStyle(color: _secundario, fontSize: 14),
                      ),
                      _dato(
                        context,
                        Icons.location_on_outlined,
                        'DirecciÃ³n',
                        s.direccion,
                      ),
                      _dato(
                        context,
                        Icons.schedule_rounded,
                        'Horario',
                        s.horario,
                      ),
                      _dato(
                        context,
                        Icons.business_outlined,
                        'Empresa',
                        s.gestora,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 35),
                _encabezadoReportes(reportes.length),
                const SizedBox(height: 20),
                if (reportes.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 38,
                    ),
                    decoration: BoxDecoration(
                      color: _tarjeta,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: _linea),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          Icons.forum_outlined,
                          size: 46,
                          color: _secundario,
                        ),
                        const SizedBox(height: 15),
                        Text(
                          'AÃºn no hay reportes',
                          style: TextStyle(
                            color: _texto,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          'Â¡SÃ© el primero en compartir informaciÃ³n sobre esta sede!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _secundario,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ...reportes.map(_reporte),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sede;
    final reportes = [...s.reportes]
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        title: Text(
          s.nombre,
          style: TextStyle(color: _texto, fontWeight: FontWeight.w800),
        ),
        backgroundColor: _fondo,
        foregroundColor: _texto,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Paleta.lima,
        foregroundColor: Paleta.marino,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Reportar',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => NuevoReporteScreen(sede: s)),
          );
          if (mounted) setState(() {});
        },
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final alto = constraints.maxHeight;

          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: _oscuro
                          ? Paleta.escamasOscuro
                          : Paleta.escamasClaro,
                      opacidad: 0.20,
                      centro: Offset(-ancho * 0.02, alto * 0.38),
                      radioX: ancho * 0.42,
                      radioY: alto * 0.19,
                      escala: (ancho / 390 * 0.62).clamp(0.5, 0.9),
                      semilla: 0,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: _oscuro
                          ? Paleta.escamasOscuro
                          : Paleta.escamasClaro,
                      opacidad: 0.20,
                      centro: Offset(ancho * 1.02, alto * 0.73),
                      radioX: ancho * 0.42,
                      radioY: alto * 0.19,
                      escala: (ancho / 390 * 0.62).clamp(0.5, 0.9),
                      semilla: 7919,
                      giro: 0.21,
                    ),
                  ),
                ),
              ),
              ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 110),
                children: [_contenido(s, reportes)],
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
