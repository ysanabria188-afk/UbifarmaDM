// Pantalla que muestra el catalogo de medicamentos de una sede
// Permite consultar la disponibilidad, buscar medicamentos y filtrar los resultados según su estado
// Incluye indicadores de disponibilidad y resumen del catalogo

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/local/models/medicamento.dart';
import '../../data/services/medicamentos_service.dart';
import '../../data/local/models/sede.dart';
import '../theme/app_theme.dart';

class MedicamentosSedeScreen extends StatefulWidget {
  final Sede sede;

  const MedicamentosSedeScreen({super.key, required this.sede});

  @override
  State<MedicamentosSedeScreen> createState() => _MedicamentosSedeScreenState();
}

class _MedicamentosSedeScreenState extends State<MedicamentosSedeScreen> {
  final _service = MedicamentosService();
  final _busquedaController = TextEditingController();

  late final Stream<List<MedicamentoItem>> _catalogo;
  late final Stream<Map<String, DisponibilidadMed>> _disp;

  String _busqueda = '';
  String _filtro = 'todos';

  // Verde medio de los segmentos seleccionados (como "Lista" en el PDF).
  Color get _verdeSeleccion => _oscuro ? Paleta.lima : Paleta.marino;
  static const _verdeOscuro = Color(0xFF263409);

  bool get _oscuro => Theme.of(context).brightness == Brightness.dark;
  Color get _texto => _oscuro ? Paleta.carbonTexto : Paleta.marino;
  Color get _secundario =>
      _oscuro ? Paleta.carbonTextoSecundario : Paleta.textoSecundario;
  Color get _tarjeta => _oscuro ? Paleta.carbonTarjeta : Colors.white;
  Color get _linea =>
      _oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.12);

  @override
  void initState() {
    super.initState();
    _catalogo = _service.catalogo();
    _disp = _service.disponibilidadDeSede(widget.sede.id);
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fondo = _oscuro ? Paleta.carbonFondo : Paleta.crema;

    return Scaffold(
      backgroundColor: fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // En PC se muestra el mismo diseÃ±o del celular, centrado.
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
                  border: escritorio ? Border.all(color: _linea) : null,
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(
                          painter: _EscamasPainter(
                            color: _oscuro
                                ? Paleta.escamasOscuro
                                : Paleta.escamasClaro,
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
                            color: _oscuro
                                ? Paleta.escamasOscuro
                                : Paleta.escamasClaro,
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
                    Column(
                      children: [
                        _cabecera(),
                        Expanded(child: _cuerpo()),
                      ],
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

  Widget _cabecera() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 14),
      decoration: BoxDecoration(
        color: _oscuro
            ? const Color(0xFF1A1E24)
            : Paleta.marino.withValues(alpha: 0.06),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Volver',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(Icons.arrow_back_rounded, color: _texto, size: 28),
          ),
          const SizedBox(width: 2),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'M',
                      style: GoogleFonts.oswald(
                        color: _texto,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: 'edicamentos',
                      style: GoogleFonts.oswald(
                        color: Paleta.lima,
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cuerpo() {
    return StreamBuilder<List<MedicamentoItem>>(
      stream: _catalogo,
      builder: (context, s1) {
        if (s1.hasError) {
          return _estadoError();
        }

        if (!s1.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        return StreamBuilder<Map<String, DisponibilidadMed>>(
          stream: _disp,
          builder: (context, s2) {
            if (s2.hasError) {
              return _estadoError();
            }

            if (!s2.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return _contenido(s1.data!, s2.data!);
          },
        );
      },
    );
  }

  Widget _estadoError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 50,
              color: Paleta.rojoNoDisponible,
            ),
            const SizedBox(height: 14),
            Text(
              'No pudimos cargar los medicamentos',
              style: GoogleFonts.oswald(
                color: _texto,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 7),
            Text(
              'Comprueba tu conexión e intántalo nuevamente más tarde.',
              style: GoogleFonts.atkinsonHyperlegible(
                color: _secundario,
                fontSize: 15,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _contenido(
    List<MedicamentoItem> todos,
    Map<String, DisponibilidadMed> disp,
  ) {
    final q = normalizarTexto(_busqueda);

    final lista = todos.where((m) {
      final hay = disp[m.id]?.disponible ?? true;

      final okFiltro =
          _filtro == 'todos' ||
          (_filtro == 'disponibles' && hay) ||
          (_filtro == 'no' && !hay);

      final okTexto = q.isEmpty || normalizarTexto(m.nombre).contains(q);

      return okFiltro && okTexto;
    }).toList();

    final disponibles = todos
        .where((m) => disp[m.id]?.disponible ?? true)
        .length;
    final noDisponibles = todos.length - disponibles;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
      children: [
        _encabezado(),
        const SizedBox(height: 18),
        _buscador(),
        const SizedBox(height: 16),
        _resumen(todos.length, disponibles, noDisponibles),
        const SizedBox(height: 22),
        _tituloSeccion(),
        const SizedBox(height: 11),
        _filtros(),
        const SizedBox(height: 14),
        _aviso(),
        const SizedBox(height: 17),
        if (lista.isEmpty)
          SizedBox(height: 230, child: _sinResultados(todos.isEmpty))
        else
          ...lista.map((m) => _item(m, disp[m.id])),
      ],
    );
  }

  Widget _encabezado() {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Paleta.lima,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.medication_outlined,
            color: Paleta.marino,
            size: 30,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.sede.nombre,
                style: GoogleFonts.oswald(
                  color: _texto,
                  fontSize: 26,
                  height: 1.1,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Disponibilidad de medicamentos',
                style: GoogleFonts.atkinsonHyperlegible(
                  color: _secundario,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buscador() {
    final oscuro = _oscuro;

    return TextField(
      controller: _busquedaController,
      onChanged: (v) => setState(() => _busqueda = v),
      style: GoogleFonts.atkinsonHyperlegible(color: _texto, fontSize: 16),
      decoration: InputDecoration(
        hintText: 'Buscar medicamento...',
        hintStyle: GoogleFonts.atkinsonHyperlegible(
          color: _secundario.withValues(alpha: 0.8),
          fontSize: 15,
        ),
        prefixIcon: Icon(
          Icons.search_rounded,
          color: oscuro ? Paleta.lima : Paleta.marino,
          size: 24,
        ),
        suffixIcon: _busqueda.isNotEmpty
            ? IconButton(
                tooltip: 'Limpiar búsqueda',
                onPressed: () {
                  _busquedaController.clear();
                  setState(() => _busqueda = '');
                },
                icon: Icon(Icons.close_rounded, color: _secundario),
              )
            : null,
        filled: true,
        fillColor: oscuro ? _verdeOscuro : Paleta.lima.withValues(alpha: 0.16),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Paleta.lima.withValues(alpha: 0.30)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Paleta.lima, width: 1.6),
        ),
      ),
    );
  }

  Widget _resumen(int total, int disponibles, int noDisponibles) {
    return Row(
      children: [
        Expanded(
          child: _DatoResumen(
            icono: Icons.medication_outlined,
            valor: '$total',
            etiqueta: 'Total',
            color: Paleta.periwinkle,
            tarjeta: _tarjeta,
            texto: _texto,
            secundario: _secundario,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _DatoResumen(
            icono: Icons.check_circle_outline_rounded,
            valor: '$disponibles',
            etiqueta: 'Disponibles',
            color: Paleta.lima,
            tarjeta: _tarjeta,
            texto: _texto,
            secundario: _secundario,
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _DatoResumen(
            icono: Icons.cancel_outlined,
            valor: '$noDisponibles',
            etiqueta: 'No disponibles',
            color: Paleta.rojoNoDisponible,
            tarjeta: _tarjeta,
            texto: _texto,
            secundario: _secundario,
          ),
        ),
      ],
    );
  }

  Widget _tituloSeccion() {
    return Text(
      'Cátalogo de medicamentos',
      style: GoogleFonts.oswald(
        color: _texto,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  /// Segmentos como el "Lista / Mapa" del PDF.
  Widget _filtros() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _oscuro ? _verdeOscuro : Paleta.lima.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Paleta.lima.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          _segmento('todos', 'Todos'),
          _segmento('disponibles', 'Disponibles'),
          _segmento('no', 'No disponibles'),
        ],
      ),
    );
  }

  Widget _segmento(String valor, String texto) {
    final seleccionado = _filtro == valor;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _filtro = valor),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: seleccionado ? _verdeSeleccion : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            border: seleccionado
                ? Border.all(color: Paleta.lima.withValues(alpha: 0.8))
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              texto,
              style: GoogleFonts.oswald(
                color: seleccionado
                    ? Colors.white
                    : (_oscuro ? Paleta.carbonTexto : Paleta.marino),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _aviso() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Paleta.periwinkle.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Paleta.periwinkle.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Paleta.periwinkle,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Información colaborativa. Si no hay reportes, se muestra como disponible. Confirma con la sede antes de ir.',
              style: GoogleFonts.atkinsonHyperlegible(
                color: _texto,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sinResultados(bool catalogoVacio) {
    final texto = _busqueda.trim();

    final titulo = catalogoVacio
        ? 'Aún no hay medicamentos'
        : texto.isNotEmpty
        ? 'No encontramos resultados'
        : 'No hay medicamentos con este filtro';

    final descripcion = catalogoVacio
        ? 'Los medicamentos aparecerán aquí­ cuando estén disponibles en el catálogo.'
        : texto.isNotEmpty
        ? 'No encontramos "$texto". Prueba con otro nombre.'
        : 'Prueba seleccionando otra categoría de disponibilidad.';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                color: Paleta.lima.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.medication_outlined,
                color: Paleta.lima,
                size: 35,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              titulo,
              style: GoogleFonts.oswald(
                color: _texto,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              descripcion,
              style: GoogleFonts.atkinsonHyperlegible(
                color: _secundario,
                fontSize: 14,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(MedicamentoItem m, DisponibilidadMed? d) {
    final hay = d?.disponible ?? true;
    final colorEstado = hay ? Paleta.lima : Paleta.rojoNoDisponible;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _linea),
      ),
      child: Row(
        children: [
          // CÃ­rculo con check / cruz, como en la lista del PDF.
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: hay ? colorEstado : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: colorEstado, width: 2.2),
            ),
            child: Icon(
              hay ? Icons.check_rounded : Icons.close_rounded,
              color: hay ? Paleta.marino : colorEstado,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  m.nombre,
                  style: GoogleFonts.oswald(
                    color: _texto,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  d == null
                      ? 'Disponible · sin reportes todavía'
                      : '${hay ? 'Disponible' : 'No disponible'} Â· ${d.fechaTexto}',
                  style: GoogleFonts.atkinsonHyperlegible(
                    color: _secundario,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: colorEstado.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: colorEstado.withValues(alpha: 0.7)),
            ),
            child: Text(
              hay ? 'Sí hay' : 'No hay',
              style: GoogleFonts.oswald(
                color: colorEstado,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DatoResumen extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;
  final Color color;
  final Color tarjeta;
  final Color texto;
  final Color secundario;

  const _DatoResumen({
    required this.icono,
    required this.valor,
    required this.etiqueta,
    required this.color,
    required this.tarjeta,
    required this.texto,
    required this.secundario,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 13),
      decoration: BoxDecoration(
        color: tarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Icon(icono, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            valor,
            style: GoogleFonts.oswald(
              color: texto,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            style: GoogleFonts.atkinsonHyperlegible(
              color: secundario,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

///escamas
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
