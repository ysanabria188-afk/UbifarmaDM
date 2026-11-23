import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/local/datos.dart';
import '../theme/app_theme.dart';
import '../auth/confirmacion_screen.dart';

class NuevoReporteScreen extends StatefulWidget {
  final Sede sede;

  const NuevoReporteScreen({super.key, required this.sede});

  @override
  State<NuevoReporteScreen> createState() => _NuevoReporteScreenState();
}

class _NuevoReporteScreenState extends State<NuevoReporteScreen> {
  final _detalle = TextEditingController();

  String? _tipo;
  double _espera = 0;
  bool _errorTipo = false;
  String? _errorDetalle;
  bool _enviando = false;

  static const _tipos = [
    ('normal', 'Todo normal', Icons.check_circle_outline_rounded),
    ('demorado', 'Demorado', Icons.schedule_rounded),
    ('lleno', 'Sede llena', Icons.groups_rounded),
    ('falta_medicamento', 'Falta medicamento', Icons.medication_outlined),
    ('queja', 'Queja', Icons.campaign_outlined),
  ];

  bool get _oscuro => Theme.of(context).brightness == Brightness.dark;
  Color get _fondo => _oscuro ? Paleta.carbonFondo : Paleta.crema;
  Color get _texto => _oscuro ? Paleta.carbonTexto : Paleta.marino;
  Color get _secundario =>
      _oscuro ? Paleta.carbonTextoSecundario : Paleta.textoSecundario;
  Color get _tarjeta => _oscuro ? Paleta.carbonTarjeta : Colors.white;
  Color get _linea =>
      _oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.12);

  @override
  void dispose() {
    _detalle.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando) return;

    final tipo = _tipo;
    final texto = _detalle.text.trim();

    String? errDetalle;

    if (tipo != null && texto.isEmpty) {
      if (tipo == 'falta_medicamento') {
        errDetalle = 'Escribe quÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â© medicamento falta';
      }
      if (tipo == 'queja') {
        errDetalle = 'CuÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â©ntanos quÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â© pasÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³';
      }
    }

    if (tipo == null || errDetalle != null) {
      setState(() {
        _errorTipo = tipo == null;
        _errorDetalle = errDetalle;
      });
      return;
    }

    setState(() {
      _errorTipo = false;
      _errorDetalle = null;
      _enviando = true;
    });

    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;

    final s = widget.sede;
    final conEspera = tipo == 'demorado' || tipo == 'lleno';

    s.reportes.add(
      Reporte(
        tipo,
        texto.isEmpty ? 'Reporte rÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¡pido de un toque' : texto,
        conEspera ? _espera.round() : 0,
        DateTime.now(),
      ),
    );

    if (tipo == 'normal' || tipo == 'demorado' || tipo == 'lleno') {
      s.estado = tipo;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => ConfirmacionScreen(sede: s)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final escritorio = constraints.maxWidth >= 700;
            final panelW = math.min(
              constraints.maxWidth - (escritorio ? 48 : 0),
              1040.0,
            );
            final panelH = math.max(
              constraints.maxHeight - (escritorio ? 32 : 0),
              300.0,
            );

            final escala = (panelW / 390 * 0.62).clamp(0.5, 0.9);
            final radioX = panelW * 0.42;
            final radioY = panelH * 0.19;

            return Center(
              child: Container(
                width: panelW,
                height: panelH,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _fondo,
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
                        _cabecera(escritorio),
                        Expanded(child: _cuerpo(escritorio)),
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

  Widget _cabecera(bool escritorio) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        escritorio ? 22 : 8,
        10,
        escritorio ? 26 : 16,
        14,
      ),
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
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              'Nuevo reporte',
              style: GoogleFonts.oswald(
                color: _texto,
                fontSize: escritorio ? 34 : 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (escritorio)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
              decoration: BoxDecoration(
                color: Paleta.lima.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: Paleta.lima.withValues(alpha: 0.30)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.edit_note_rounded,
                    color: Paleta.lima,
                    size: 19,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'COMPARTE TU EXPERIENCIA',
                    style: GoogleFonts.oswald(
                      color: Paleta.lima,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cuerpo(bool escritorio) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListView(
          padding: EdgeInsets.symmetric(
            horizontal: escritorio ? 42 : 18,
            vertical: escritorio ? 25 : 18,
          ),
          children: [
            _tarjetaSede(escritorio),
            const SizedBox(height: 27),
            _titulo(
              'ÃƒÆ’Ã¢â‚¬Å¡Ãƒâ€šÃ‚Â¿QuÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â© quieres reportar?',
              'Selecciona la situaciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n que mejor describa lo que ocurre.',
            ),
            const SizedBox(height: 18),
            _opciones(escritorio),
            if (_errorTipo) ...[
              const SizedBox(height: 13),
              const _MensajeError(
                texto: 'Elige una opciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n para continuar',
              ),
            ],
            if (_tipo == 'demorado' || _tipo == 'lleno') ...[
              const SizedBox(height: 25),
              _selectorEspera(),
            ],
            const SizedBox(height: 27),
            _titulo(
              _tipo == 'falta_medicamento' || _tipo == 'queja'
                  ? 'CuÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â©ntanos los detalles'
                  : 'InformaciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n adicional',
              _tipo == 'falta_medicamento' || _tipo == 'queja'
                  ? 'Este campo es necesario para este tipo de reporte.'
                  : 'Puedes aÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â±adir informaciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n que ayude a otras personas.',
            ),
            const SizedBox(height: 14),
            _campoDetalle(),
            const SizedBox(height: 26),
            _botonEnviar(),
            const SizedBox(height: 14),
            Center(
              child: Text(
                'Tu aporte ayuda a mantener la informaciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n actualizada.',
                textAlign: TextAlign.center,
                style: GoogleFonts.atkinsonHyperlegible(
                  color: _secundario,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 15),
          ],
        );
      },
    );
  }

  Widget _tarjetaSede(bool escritorio) {
    return Container(
      padding: const EdgeInsets.all(19),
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
        border: Border.all(color: Paleta.lima.withValues(alpha: 0.30)),
      ),
      child: Row(
        children: [
          Container(
            width: escritorio ? 55 : 49,
            height: escritorio ? 55 : 49,
            decoration: BoxDecoration(
              color: Paleta.lima,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.location_on_outlined,
              color: _oscuro ? Paleta.marino : Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EstÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¡s reportando en',
                  style: GoogleFonts.atkinsonHyperlegible(
                    color: _secundario,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  widget.sede.nombre,
                  style: GoogleFonts.oswald(
                    color: _texto,
                    fontSize: escritorio ? 25 : 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _titulo(String titulo, String descripcion) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          style: GoogleFonts.oswald(
            color: _texto,
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          descripcion,
          style: GoogleFonts.atkinsonHyperlegible(
            color: _secundario,
            fontSize: 15,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _opciones(bool escritorio) {
    final anchoDisponible = MediaQuery.sizeOf(context).width;
    final ancho = escritorio
        ? ((anchoDisponible - 150) / 3).clamp(190.0, 285.0).toDouble()
        : ((anchoDisponible - 44 - 12) / 2).clamp(140.0, 260.0).toDouble();

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _tipos.map((e) {
        return SizedBox(
          width: ancho,
          child: _OpcionTipo(
            icono: e.$3,
            texto: e.$2,
            seleccionado: _tipo == e.$1,
            onTap: () {
              setState(() {
                _tipo = e.$1;
                _errorTipo = false;
                _errorDetalle = null;
              });
            },
            oscuro: _oscuro,
            textoColor: _texto,
          ),
        );
      }).toList(),
    );
  }

  Widget _selectorEspera() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _linea),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Paleta.lima.withValues(alpha: 0.17),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.timer_outlined,
                  color: Paleta.lima,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Tiempo de espera',
                  style: GoogleFonts.oswald(
                    color: _texto,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${_espera.round()} min',
                style: GoogleFonts.oswald(
                  color: Paleta.lima,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Slider(
            value: _espera,
            min: 0,
            max: 240,
            divisions: 16,
            label: '${_espera.round()} min',
            semanticFormatterCallback: (v) => '${v.round()} minutos',
            activeColor: Paleta.lima,
            inactiveColor: Paleta.lima.withValues(alpha: 0.20),
            onChanged: (v) {
              setState(() => _espera = v);
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sin espera',
                style: GoogleFonts.atkinsonHyperlegible(
                  color: _secundario,
                  fontSize: 13,
                ),
              ),
              Text(
                '240 min',
                style: GoogleFonts.atkinsonHyperlegible(
                  color: _secundario,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _campoDetalle() {
    return TextField(
      controller: _detalle,
      maxLines: 4,
      minLines: 3,
      textCapitalization: TextCapitalization.sentences,
      style: GoogleFonts.atkinsonHyperlegible(color: _texto, fontSize: 16),
      onChanged: (_) {
        if (_errorDetalle != null) {
          setState(() => _errorDetalle = null);
        }
      },
      decoration: decoracionCampo(
        context,
        etiqueta: 'Detalle',
        ayuda: 'Ej: fila hasta la puerta, no hay losartÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â¡n',
        icono: Icons.edit_note_rounded,
      ).copyWith(alignLabelWithHint: true, errorText: _errorDetalle),
    );
  }

  Widget _botonEnviar() {
    return SizedBox(
      height: 55,
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: Paleta.lima,
          foregroundColor: Paleta.marino,
          disabledBackgroundColor: Paleta.lima.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: _enviando ? null : _enviar,
        icon: _enviando
            ? SizedBox(
                width: 21,
                height: 21,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: _oscuro ? Paleta.marino : Colors.white,
                ),
              )
            : const Icon(Icons.send_rounded),
        label: Text(
          _enviando ? 'Enviando reporte...' : 'Enviar reporte',
          style: GoogleFonts.oswald(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _OpcionTipo extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool seleccionado;
  final VoidCallback onTap;
  final bool oscuro;
  final Color textoColor;

  const _OpcionTipo({
    required this.icono,
    required this.texto,
    required this.seleccionado,
    required this.onTap,
    required this.oscuro,
    required this.textoColor,
  });

  @override
  Widget build(BuildContext context) {
    final fondo = seleccionado
        ? Paleta.lima
        : (oscuro ? Paleta.carbonTarjeta : Colors.white);
    final frente = seleccionado ? Paleta.marino : textoColor;
    final borde = seleccionado
        ? Paleta.lima
        : (oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.15));

    return Semantics(
      button: true,
      selected: seleccionado,
      label: texto,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: fondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(19),
          side: BorderSide(color: borde, width: seleccionado ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(19),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 118),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: seleccionado
                              ? Paleta.marino.withValues(alpha: 0.09)
                              : Paleta.lima.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          icono,
                          size: 24,
                          color: seleccionado
                              ? (oscuro ? Paleta.marino : Colors.white)
                              : Paleta.lima,
                        ),
                      ),
                      if (seleccionado)
                        Icon(
                          Icons.check_circle_rounded,
                          color: oscuro ? Paleta.marino : Colors.white,
                          size: 22,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    texto,
                    style: GoogleFonts.oswald(
                      color: frente,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MensajeError extends StatelessWidget {
  final String texto;

  const _MensajeError({required this.texto});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;

    return Row(
      children: [
        Icon(Icons.error_outline_rounded, color: color, size: 19),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: GoogleFonts.atkinsonHyperlegible(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// Escamas con la misma distribuciÃƒÆ’Ã†â€™Ãƒâ€šÃ‚Â³n y algoritmo de la pantalla
/// MedicamentosSedeScreen.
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
