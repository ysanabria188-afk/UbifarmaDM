// Pestaña que muestra el listado de sedes disponibles
// Permite buscar establecimientos por nombre o empresa gestora, filtrar los resultados segun su estado y consultar su informacion

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/local/datos.dart';
import '../theme/app_theme.dart';
import '../components/estado_chip.dart';
import 'detalle_sede_screen.dart';

class SedesTab extends StatefulWidget {
  const SedesTab({super.key});

  @override
  State<SedesTab> createState() => _SedesTabState();
}

class _SedesTabState extends State<SedesTab> {
  String _q = '';
  String _filtro = 'todas';

  static const _filtros = {
    'todas': 'Todas',
    'normal': 'Normal',
    'demorado': 'Demorado',
    'lleno': 'Lleno',
  };

  String _ultimoReporte(Sede s) {
    if (s.reportes.isEmpty) return 'Sin reportes todavía';

    final f = s.reportes
        .map((r) => r.fecha)
        .reduce((a, b) => a.isAfter(b) ? a : b);

    return 'Último reporte ${hace(f)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = theme.textTheme;
    final c = theme.colorScheme;
    final oscuro = theme.brightness == Brightness.dark;

    final lista = sedes.where((s) {
      final coincide =
          s.nombre.toLowerCase().contains(_q) ||
          s.gestora.toLowerCase().contains(_q);

      final estadoOk = _filtro == 'todas' || s.estado == _filtro;

      return coincide && estadoOk;
    }).toList();

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: const Text('Sedes'),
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
              // Escamas decorativas superiores.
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

              // Contenido.
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: escritorio ? 30 : 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 22),

                        Text(
                          'Encuentra una sede',
                          style: t.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: c.onSurface,
                          ),
                        ),

                        const SizedBox(height: 7),

                        Text(
                          'Consulta su estado y la información más reciente.',
                          style: t.bodyMedium?.copyWith(
                            color: c.onSurfaceVariant,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Buscador.
                        SearchBar(
                          hintText: 'Buscar sede o empresa',
                          leading: Icon(
                            Icons.search_rounded,
                            color: c.onSurfaceVariant,
                          ),
                          elevation: const WidgetStatePropertyAll(0),
                          backgroundColor: WidgetStatePropertyAll(
                            oscuro ? Paleta.carbonTarjeta : Colors.white,
                          ),
                          side: WidgetStatePropertyAll(
                            BorderSide(
                              color: c.outlineVariant.withValues(alpha: 0.7),
                            ),
                          ),
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(17),
                            ),
                          ),
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 18),
                          ),
                          onChanged: (v) {
                            setState(() {
                              _q = v.trim().toLowerCase();
                            });
                          },
                        ),

                        const SizedBox(height: 20),

                        // Filtros.
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: _filtros.entries.map((e) {
                              final sel = _filtro == e.key;

                              return Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: ChoiceChip(
                                  label: Text(e.value),
                                  selected: sel,
                                  showCheckmark: false,
                                  selectedColor: Paleta.lima,
                                  backgroundColor: oscuro
                                      ? Paleta.carbonTarjeta
                                      : Colors.white,
                                  side: BorderSide(
                                    color: sel
                                        ? Paleta.lima
                                        : c.outlineVariant.withValues(
                                            alpha: 0.8,
                                          ),
                                  ),
                                  labelStyle: t.labelLarge?.copyWith(
                                    color: sel
                                        ? Paleta.marino
                                        : c.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 13,
                                    vertical: 8,
                                  ),
                                  onSelected: (_) {
                                    setState(() {
                                      _filtro = e.key;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 17),

                        // Resultados.
                        Expanded(
                          child: lista.isEmpty
                              ? _SinResultados(
                                  texto: t,
                                  colores: c,
                                  onLimpiar: () {
                                    setState(() {
                                      _q = '';
                                      _filtro = 'todas';
                                    });
                                  },
                                )
                              : ListView.builder(
                                  padding: const EdgeInsets.only(
                                    top: 3,
                                    bottom: 25,
                                  ),
                                  itemCount: lista.length,
                                  itemBuilder: (context, i) {
                                    final s = lista[i];

                                    return _TarjetaSede(
                                      sede: s,
                                      ultimoReporte: _ultimoReporte(s),
                                      oscuro: oscuro,
                                      onTap: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                DetalleSedeScreen(sede: s),
                                          ),
                                        );

                                        if (mounted) {
                                          setState(() {});
                                        }
                                      },
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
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

// ---------------------------------------------------------
// TARJETA DE SEDE
// ---------------------------------------------------------

class _TarjetaSede extends StatelessWidget {
  final Sede sede;
  final String ultimoReporte;
  final bool oscuro;
  final VoidCallback onTap;

  const _TarjetaSede({
    required this.sede,
    required this.ultimoReporte,
    required this.oscuro,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: oscuro ? Paleta.carbonTarjeta : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: oscuro
              ? Paleta.carbonLinea
              : Paleta.marino.withValues(alpha: 0.10),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(19),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        sede.nombre,
                        style: t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: c.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    EstadoChip(estado: sede.estado),
                  ],
                ),

                const SizedBox(height: 17),

                Row(
                  children: [
                    Icon(
                      Icons.business_outlined,
                      size: 19,
                      color: c.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        sede.gestora,
                        style: t.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 11),

                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 19,
                      color: c.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        sede.horario,
                        style: t.bodySmall?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Divider(
                  height: 1,
                  color: c.outlineVariant.withValues(alpha: 0.55),
                ),

                const SizedBox(height: 13),

                Row(
                  children: [
                    Icon(
                      Icons.update_rounded,
                      size: 18,
                      color: c.onSurfaceVariant,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        ultimoReporte,
                        style: t.bodySmall?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: c.onSurfaceVariant,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// ESTADO VACÍO
// ---------------------------------------------------------

class _SinResultados extends StatelessWidget {
  final TextTheme texto;
  final ColorScheme colores;
  final VoidCallback onLimpiar;

  const _SinResultados({
    required this.texto,
    required this.colores,
    required this.onLimpiar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                color: Paleta.lima.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.search_off_rounded,
                size: 37,
                color: Paleta.lima,
              ),
            ),
            const SizedBox(height: 19),
            Text(
              'No encontramos sedes',
              style: texto.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: colores.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Prueba con otro nombre o cambia el filtro seleccionado.',
              style: texto.bodyMedium?.copyWith(
                color: colores.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 17),
            TextButton.icon(
              onPressed: onLimpiar,
              icon: const Icon(Icons.filter_alt_off_rounded),
              label: const Text('Limpiar búsqueda y filtros'),
            ),
          ],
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
