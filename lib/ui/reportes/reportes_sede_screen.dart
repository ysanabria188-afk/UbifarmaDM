
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/local/models/reporte_sede.dart';
import '../../data/local/models/sede.dart';
import '../../data/services/sede_service.dart';
import '../../data/local/models/tipos_reporte.dart';
import '../theme/app_theme.dart';
import '../medicamentos/medicamentos_sede_screen.dart';

class ReportesSedeScreen extends StatefulWidget {
  final Sede sede;

  const ReportesSedeScreen({super.key, required this.sede});

  @override
  State<ReportesSedeScreen> createState() => _ReportesSedeScreenState();
}

class _ReportesSedeScreenState extends State<ReportesSedeScreen> {
  late final Stream<List<ReporteSede>> _stream;
  String? _tipoSel;

  bool get _oscuro => Theme.of(context).brightness == Brightness.dark;
  Color get _fondo => _oscuro ? Paleta.carbonFondo : Paleta.crema;
  Color get _texto => _oscuro ? Paleta.carbonTexto : Paleta.marino;
  Color get _secundario =>_oscuro ? Paleta.carbonTextoSecundario : Paleta.textoSecundario;

  @override
  void initState() {
    super.initState();
    _stream = SedesService().reportesDeSede(widget.sede.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      appBar: AppBar(
        backgroundColor: _fondo,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Reportes de sede',
          style: TextStyle(
            color: _texto,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final escritorio = constraints.maxWidth >= 700;
          final panelW = constraints.maxWidth;
          final panelH = constraints.maxHeight;

          final escala = (panelW / 390 * 0.62).clamp(0.5, 0.9);
          final radioX = panelW * 0.42;
          final radioY = panelH * 0.19;

          return Stack(
            children: [
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: Paleta.lima,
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
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _EscamasPainter(
                      color: Paleta.lima,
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
              StreamBuilder<List<ReporteSede>>(
                stream: _stream,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return _estadoError(snap.error.toString());
                  }

                  if (!snap.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final todos = snap.data!;

                  return _tipoSel == null
                      ? _elegirTipo(todos, escritorio)
                      : _listaDeTipo(todos, escritorio);
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _estadoError(String mensaje) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 46,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 14),
            Text(
              'No pudimos cargar los reportes',
              style: TextStyle(
                color: _texto,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 7),
            Text(
              mensaje,
              style: TextStyle(color: _secundario),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _encabezado(bool escritorio) {
    return Container(
      padding: EdgeInsets.all(escritorio ? 22 : 17),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Paleta.lima.withValues(alpha: 0.19),
            Paleta.lima.withValues(alpha: 0.07),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Paleta.lima.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: escritorio ? 55 : 45,
            height: escritorio ? 55 : 45,
            decoration: BoxDecoration(
              color: Paleta.lima,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.assessment_outlined,
              color: Paleta.marino,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Información de reportes',
                  style: TextStyle(
                    color: _secundario,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.sede.nombre,
                  style: TextStyle(
                    color: _texto,
                    fontSize: escritorio ? 24 : 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _elegirTipo(List<ReporteSede> todos, bool escritorio) {
    final total = todos.length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: escritorio ? 38 : 18,
            vertical: escritorio ? 26 : 12,
          ),
          children: [
            _encabezado(escritorio),
            SizedBox(height: escritorio ? 30 : 25),
            Text(
              '¿Qué información buscas?',
              style: TextStyle(
                color: _texto,
                fontSize: escritorio ? 30 : 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Selecciona una categoría para consultar los reportes de esta sede.',
              style: TextStyle(
                color: _secundario,
                fontSize: 15,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 19),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 13,
              ),
              decoration: BoxDecoration(
                color: Paleta.lima.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: Paleta.lima.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bar_chart_rounded, color: Paleta.lima),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Reportes registrados',
                      style: TextStyle(
                        color: _texto,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '$total',
                    style: const TextStyle(
                      color: Paleta.lima,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _TarjetaTipo(
              icono: Icons.medication_outlined,
              texto: 'Medicamentos de esta sede',
              descripcion: 'Consulta la disponibilidad de medicamentos.',
              cuantos: null,
              oscuro: _oscuro,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MedicamentosSedeScreen(sede: widget.sede),
                  ),
                );
              },
            ),
            ...tiposReporte
                .where((tp) => tp.$1 != 'falta_medicamento')
                .map((tp) {
              final cuantos = todos.where((r) => r.tipo == tp.$1).length;

              return _TarjetaTipo(
                icono: tp.$3,
                texto: tp.$2,
                descripcion: _descripcionTipo(tp.$1),
                cuantos: cuantos,
                oscuro: _oscuro,
                onTap: () {
                  setState(() => _tipoSel = tp.$1);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  String _descripcionTipo(String tipo) {
    switch (tipo) {
      case 'normal':
        return 'Reportes sobre atención y funcionamiento normal.';
      case 'demorado':
        return 'Información sobre demoras y tiempos de espera.';
      case 'lleno':
        return 'Reportes sobre ocupación de la sede.';
      case 'queja':
        return 'Comentarios y situaciones reportadas por usuarios.';
      default:
        return 'Consulta los reportes de esta categoría.';
    }
  }

  Widget _listaDeTipo(List<ReporteSede> todos, bool escritorio) {
    final lista = todos.where((r) => r.tipo == _tipoSel).toList();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                escritorio ? 30 : 10,
                9,
                escritorio ? 30 : 18,
                12,
              ),
              child: Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _tipoSel = null);
                    },
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Categorías'),
                  ),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      etiquetaTipo(_tipoSel!),
                      style: TextStyle(
                        color: _texto,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                escritorio ? 30 : 18,
                0,
                escritorio ? 30 : 18,
                13,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Paleta.lima.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Paleta.lima.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.receipt_long_outlined,
                      color: Paleta.lima,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Reportes de esta categoría',
                        style: TextStyle(
                          color: _texto,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '${lista.length}',
                      style: const TextStyle(
                        color: Paleta.lima,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: lista.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: Paleta.lima.withValues(alpha: 0.13),
                                borderRadius: BorderRadius.circular(23),
                              ),
                              child: const Icon(
                                Icons.inbox_outlined,
                                color: Paleta.lima,
                                size: 36,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aún no hay reportes',
                              style: TextStyle(
                                color: _texto,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 7),
                            Text(
                              'Cuando alguien comparta información de esta categoría, aparecerá aquí.',
                              style: TextStyle(
                                color: _secundario,
                                height: 1.45,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        escritorio ? 30 : 18,
                        4,
                        escritorio ? 30 : 18,
                        20,
                      ),
                      itemCount: lista.length,
                      itemBuilder: (_, i) => _ItemReporte(
                        r: lista[i],
                        oscuro: _oscuro,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TarjetaTipo extends StatelessWidget {
  final IconData icono;
  final String texto;
  final String descripcion;
  final int? cuantos;
  final VoidCallback onTap;
  final bool oscuro;

  const _TarjetaTipo({
    required this.icono,
    required this.texto,
    required this.descripcion,
    required this.cuantos,
    required this.onTap,
    required this.oscuro,
  });

  @override
  Widget build(BuildContext context) {
    final textoColor = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final secundario =
        oscuro ? Paleta.carbonTextoSecundario : Paleta.textoSecundario;
    final fondo = oscuro ? Paleta.carbonTarjeta : Colors.white;
    final linea = oscuro
        ? Paleta.carbonLinea
        : Paleta.marino.withValues(alpha: 0.12);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: fondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: BorderSide(color: linea),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 47,
                  height: 47,
                  decoration: BoxDecoration(
                    color: Paleta.lima.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(icono, size: 25, color: Paleta.lima),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texto,
                        style: TextStyle(
                          color: textoColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        descripcion,
                        style: TextStyle(
                          color: secundario,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 9),
                if (cuantos != null)
                  Container(
                    constraints: const BoxConstraints(minWidth: 31),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Paleta.lima.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      '$cuantos',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Paleta.lima,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                const SizedBox(width: 5),
                Icon(Icons.chevron_right_rounded, color: secundario),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemReporte extends StatelessWidget {
  final ReporteSede r;
  final bool oscuro;

  const _ItemReporte({
    required this.r,
    required this.oscuro,
  });

  @override
  Widget build(BuildContext context) {
    final textoColor = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final secundario =
        oscuro ? Paleta.carbonTextoSecundario : Paleta.textoSecundario;
    final fondo = oscuro ? Paleta.carbonTarjeta : Colors.white;
    final linea = oscuro
        ? Paleta.carbonLinea
        : Paleta.marino.withValues(alpha: 0.12);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: linea),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: Paleta.lima.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(iconoTipo(r.tipo), color: Paleta.lima, size: 23),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  etiquetaTipo(r.tipo),
                  style: TextStyle(
                    color: textoColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
                if (r.detalle.isNotEmpty) ...[
                  const SizedBox(height: 7),
                  Text(
                    r.detalle,
                    style: TextStyle(color: textoColor, height: 1.4),
                  ),
                ],
                if (r.esperaMin > 0) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Paleta.lima.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          color: Paleta.lima,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Espera: ${r.esperaMin} min',
                          style: TextStyle(
                            color: textoColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 11),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: secundario,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      r.fechaTexto,
                      style: TextStyle(
                        color: secundario,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mismo algoritmo de escamas de MedicamentosSedeScreen.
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
          final irregularidad =
              lados == 4 ? 1.0 : 0.74 + _random(seed * 53 + lado) * 0.40;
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
