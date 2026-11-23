import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/local/models/medicamento.dart';
import '../../data/services/medicamentos_service.dart';
import '../../data/local/models/sede.dart';
import '../../data/services/sede_service.dart';
import '../../data/local/models/tipos_reporte.dart';
import '../theme/app_theme.dart';

const _tipoDisponibilidad = 'disponibilidad';

class ReportarSedeScreen extends StatefulWidget {
  final Sede sede;

  const ReportarSedeScreen({super.key, required this.sede});

  @override
  State<ReportarSedeScreen> createState() => _ReportarSedeScreenState();
}

class _ReportarSedeScreenState extends State<ReportarSedeScreen> {
  final _detalle = TextEditingController();
  final _scrollMeds = ScrollController();
  final _medService = MedicamentosService();

  late final Stream<List<MedicamentoItem>> _catalogo;

  String? _tipo;
  double _espera = 0;
  bool _errorTipo = false;
  String? _errorDetalle;
  bool _enviando = false;

  MedicamentoItem? _med;
  String _busquedaMed = '';

  static const _verdeOscuro = Color(0xFF263409);

  bool get _oscuro => Theme.of(context).brightness == Brightness.dark;

  Color get _fondo => _oscuro ? Paleta.carbonFondo : Paleta.crema;
  Color get _texto => _oscuro ? Paleta.carbonTexto : Paleta.marino;
  Color get _secundario =>
      _oscuro ? Paleta.carbonTextoSecundario : Paleta.textoSecundario;
  Color get _tarjeta => _oscuro ? Paleta.carbonTarjeta : Colors.white;
  Color get _linea =>
      _oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.12);

  @override
  void initState() {
    super.initState();
    _catalogo = _medService.catalogo();
  }

  @override
  void dispose() {
    _detalle.dispose();
    _scrollMeds.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final tipo = _tipo;
    final texto = _detalle.text.trim();

    String? errDetalle;

    if (tipo == 'queja' && texto.isEmpty) {
      errDetalle = 'CuÃƒÆ’Ã‚Â©ntanos quÃƒÆ’Ã‚Â© pasÃƒÆ’Ã‚Â³';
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

    try {
      await SedesService().reportar(
        sedeId: widget.sede.id,
        tipo: tipo,
        detalle: texto,
        esperaMin: (tipo == 'demorado' || tipo == 'lleno')
            ? _espera.round()
            : 0,
      );

      navigator.pop();

      messenger.showSnackBar(
        const SnackBar(content: Text('Ãƒâ€šÃ‚Â¡Gracias por reportar!')),
      );
    } catch (e) {
      if (mounted) setState(() => _enviando = false);

      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo enviar el reporte: $e')),
      );
    }
  }

  Future<void> _enviarDisponibilidad(bool disponible) async {
    final med = _med;

    if (med == null || _enviando) return;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _enviando = true);

    try {
      await _medService.reportarDisponibilidad(
        sede: widget.sede,
        med: med,
        disponible: disponible,
      );

      navigator.pop();

      messenger.showSnackBar(
        const SnackBar(
          content: Text('Ãƒâ€šÃ‚Â¡Gracias! Disponibilidad actualizada'),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _enviando = false);

      messenger.showSnackBar(SnackBar(content: Text('No se pudo enviar: $e')));
    }
  }

  Future<void> _agregar(String inicial) async {
    final messenger = ScaffoldMessenger.of(context);
    var texto = inicial.trim();

    final nombre = await showDialog<String>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Agregar medicamento'),
        content: TextFormField(
          initialValue: texto,
          autofocus: true,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (v) => texto = v,
          decoration: const InputDecoration(
            labelText: 'Nombre y presentaciÃƒÆ’Ã‚Â³n',
            helperText: 'Ej: LosartÃƒÆ’Ã‚Â¡n 50 mg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dctx, texto.trim()),
            child: const Text('Agregar'),
          ),
        ],
      ),
    );

    if (nombre == null || nombre.length < 2) return;

    try {
      final creado = await _medService.agregarMedicamento(nombre);

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            creado
                ? '"$nombre" agregado. Aparece disponible en todas las sedes'
                : '"$nombre" ya estaba en la lista',
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo agregar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final anchoPantalla = MediaQuery.sizeOf(context).width;
    final escritorio = anchoPantalla >= 700;

    final anchoPanel = escritorio
        ? math.min(anchoPantalla - 64, 1050.0)
        : anchoPantalla;

    final opciones = <(String, String, IconData)>[
      ...tiposReporte.where((e) => e.$1 != 'falta_medicamento'),
      (
        _tipoDisponibilidad,
        'Medicamentos de esta sede',
        Icons.medication_outlined,
      ),
    ];

    final conEspera = _tipo == 'demorado' || _tipo == 'lleno';
    final detalleObligatorio = _tipo == 'queja';
    final esDisponibilidad = _tipo == _tipoDisponibilidad;

    return Scaffold(
      backgroundColor: _fondo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final panelH = constraints.maxHeight;
            final radioX = anchoPanel * 0.42;
            final radioY = panelH * 0.25;
            final escala = (math.min(anchoPanel, panelH) / 560 * 0.85).clamp(
              0.5,
              1.0,
            );

            return Center(
              child: Container(
                width: anchoPanel,
                height: panelH,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: _fondo,
                  borderRadius: BorderRadius.circular(escritorio ? 26 : 0),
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
                            centro: Offset(-anchoPanel * 0.02, panelH * 0.35),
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
                            centro: Offset(anchoPanel * 1.02, panelH * 0.76),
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
                        Expanded(
                          child: _contenido(
                            opciones: opciones,
                            conEspera: conEspera,
                            detalleObligatorio: detalleObligatorio,
                            esDisponibilidad: esDisponibilidad,
                            escritorio: escritorio,
                          ),
                        ),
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
        escritorio ? 24 : 16,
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
          const SizedBox(width: 4),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Nuevo reporte',
                style: GoogleFonts.oswald(
                  color: _texto,
                  fontSize: escritorio ? 38 : 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _contenido({
    required List<(String, String, IconData)> opciones,
    required bool conEspera,
    required bool detalleObligatorio,
    required bool esDisponibilidad,
    required bool escritorio,
  }) {
    final anchoContenido = escritorio ? 850.0 : double.infinity;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: anchoContenido),
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            escritorio ? 30 : 18,
            24,
            escritorio ? 30 : 18,
            32,
          ),
          children: [
            _encabezadoSede(escritorio),
            const SizedBox(height: 28),
            _tituloPregunta(),
            const SizedBox(height: 18),
            _opcionesReporte(opciones, escritorio),
            if (_errorTipo)
              Padding(
                padding: const EdgeInsets.only(top: 13),
                child: _MensajeError(
                  texto: 'Elige una opciÃƒÆ’Ã‚Â³n para continuar',
                ),
              ),
            if (esDisponibilidad) ...[
              const SizedBox(height: 25),
              _selectorMedicamento(),
              const SizedBox(height: 18),
              if (_med != null) ...[
                _medicamentoSeleccionado(),
                const SizedBox(height: 18),
                Text(
                  'Ãƒâ€šÃ‚Â¿Hay ${_med!.nombre} en esta sede?',
                  style: GoogleFonts.oswald(
                    color: _texto,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
              ],
              _botonDisponibilidad(true),
              const SizedBox(height: 10),
              _botonDisponibilidad(false),
            ] else ...[
              if (conEspera) ...[const SizedBox(height: 25), _selectorEspera()],
              const SizedBox(height: 27),
              _seccionDetalle(detalleObligatorio),
              const SizedBox(height: 24),
              _botonEnviar(),
            ],
            const SizedBox(height: 18),
            Text(
              'Tu aporte ayuda a mantener la informaciÃƒÆ’Ã‚Â³n actualizada.',
              textAlign: TextAlign.center,
              style: GoogleFonts.atkinsonHyperlegible(
                color: _secundario,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _encabezadoSede(bool escritorio) {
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
        border: Border.all(color: Paleta.lima.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Container(
            width: escritorio ? 56 : 50,
            height: escritorio ? 56 : 50,
            decoration: BoxDecoration(
              color: Paleta.lima,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              color: Paleta.marino,
              size: 29,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'EstÃƒÆ’Ã‚Â¡s reportando en',
                  style: GoogleFonts.atkinsonHyperlegible(
                    color: _secundario,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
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

  Widget _tituloPregunta() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ãƒâ€šÃ‚Â¿QuÃƒÆ’Ã‚Â© quieres reportar?',
          style: GoogleFonts.oswald(
            color: _texto,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Selecciona la situaciÃƒÆ’Ã‚Â³n que mejor describa lo que ocurre.',
          style: GoogleFonts.atkinsonHyperlegible(
            color: _secundario,
            fontSize: 16,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _opcionesReporte(
    List<(String, String, IconData)> opciones,
    bool escritorio,
  ) {
    final columnas = escritorio ? 3 : 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        const espacio = 12.0;
        final ancho =
            (constraints.maxWidth - espacio * (columnas - 1)) / columnas;

        return Wrap(
          spacing: espacio,
          runSpacing: espacio,
          children: opciones.map((e) {
            return SizedBox(
              width: ancho,
              child: _OpcionTipo(
                icono: e.$3,
                texto: e.$2,
                seleccionado: _tipo == e.$1,
                oscuro: _oscuro,
                onTap: () {
                  setState(() {
                    _tipo = e.$1;
                    _errorTipo = false;
                    _errorDetalle = null;
                  });
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _selectorEspera() {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: _linea),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconoSeccion(Icons.timer_outlined),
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
          const SizedBox(height: 12),
          Slider(
            value: _espera,
            min: 0,
            max: 240,
            divisions: 16,
            label: '${_espera.round()} min',
            onChanged: (v) => setState(() => _espera = v),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Sin espera',
                style: GoogleFonts.atkinsonHyperlegible(color: _secundario),
              ),
              Text(
                '240 min',
                style: GoogleFonts.atkinsonHyperlegible(color: _secundario),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _seccionDetalle(bool obligatorio) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          obligatorio
              ? 'CuÃƒÆ’Ã‚Â©ntanos los detalles'
              : 'InformaciÃƒÆ’Ã‚Â³n adicional',
          style: GoogleFonts.oswald(
            color: _texto,
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          obligatorio ? 'Este campo es necesario para este tipo de reporte.' : 'Puedes aÃƒÆ’Ã‚Â±adir informaciÃƒÆ’Ã‚Â³n que ayude a otras personas.',
          style: GoogleFonts.atkinsonHyperlegible(
            color: _secundario,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 13),
        TextField(
          controller: _detalle,
          maxLines: 4,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          style: GoogleFonts.atkinsonHyperlegible(color: _texto, fontSize: 16),
          onChanged: (_) {
            if (_errorDetalle != null) {
              setState(() => _errorDetalle = null);
            }
          },
          decoration: InputDecoration(
            labelText: obligatorio ? 'Detalle' : 'Detalle (opcional)',
            hintText: 'Ej: fila hasta la puerta',
            hintStyle: GoogleFonts.atkinsonHyperlegible(
              color: _secundario.withValues(alpha: 0.8),
            ),
            prefixIcon: const Padding(
              padding: EdgeInsets.only(bottom: 55),
              child: Icon(Icons.edit_note_rounded, color: Paleta.lima),
            ),
            filled: true,
            fillColor: _tarjeta,
            errorText: _errorDetalle,
            alignLabelWithHint: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide(color: _linea),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: BorderSide(color: _linea),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(17),
              borderSide: const BorderSide(color: Paleta.lima, width: 1.7),
            ),
          ),
        ),
      ],
    );
  }

  Widget _selectorMedicamento() {
    final alto = (MediaQuery.sizeOf(context).height * 0.40)
        .clamp(260.0, 430.0)
        .toDouble();

    return StreamBuilder<List<MedicamentoItem>>(
      stream: _catalogo,
      builder: (context, snap) {
        if (snap.hasError) {
          return _mensajeEstado('No se pudo cargar el catÃƒÆ’Ã‚Â¡logo');
        }

        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final q = normalizarTexto(_busquedaMed);

        final lista = snap.data!
            .where((m) => q.isEmpty || normalizarTexto(m.nombre).contains(q))
            .toList();

        final texto = _busquedaMed.trim();

        return Container(
          padding: const EdgeInsets.all(18),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selecciona un medicamento',
                          style: GoogleFonts.oswald(
                            color: _texto,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${snap.data!.length} medicamentos en el catÃƒÆ’Ã‚Â¡logo',
                          style: GoogleFonts.atkinsonHyperlegible(
                            color: _secundario,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Agregar medicamento',
                    onPressed: () => _agregar(_busquedaMed),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                onChanged: (v) => setState(() => _busquedaMed = v),
                style: GoogleFonts.atkinsonHyperlegible(color: _texto),
                decoration: InputDecoration(
                  hintText: 'Buscar medicamento',
                  hintStyle: GoogleFonts.atkinsonHyperlegible(
                    color: _secundario,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Paleta.lima,
                  ),
                  suffixIcon: _busquedaMed.isNotEmpty
                      ? IconButton(
                          tooltip: 'Limpiar bÃƒÆ’Ã‚Âºsqueda',
                          onPressed: () => setState(() => _busquedaMed = ''),
                          icon: Icon(Icons.close_rounded, color: _secundario),
                        )
                      : null,
                  filled: true,
                  fillColor: _oscuro
                      ? _verdeOscuro
                      : Paleta.lima.withValues(alpha: 0.12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide(
                      color: Paleta.lima.withValues(alpha: 0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: Paleta.lima,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (lista.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.medication_outlined,
                        size: 35,
                        color: Paleta.lima,
                      ),
                      const SizedBox(height: 9),
                      Text(
                        snap.data!.isEmpty
                            ? 'AÃƒÆ’Ã‚Âºn no hay medicamentos en la lista'
                            : 'No encontramos "$texto"',
                        style: GoogleFonts.atkinsonHyperlegible(
                          color: _secundario,
                          fontSize: 15,
                        ),
                      ),
                      if (texto.isNotEmpty) ...[
                        const SizedBox(height: 13),
                        FilledButton.tonalIcon(
                          onPressed: () => _agregar(texto),
                          icon: const Icon(Icons.add_rounded),
                          label: Text('Agregar "$texto"'),
                        ),
                      ],
                    ],
                  ),
                )
              else
                SizedBox(
                  height: alto,
                  child: Scrollbar(
                    controller: _scrollMeds,
                    thumbVisibility: true,
                    child: ListView.builder(
                      controller: _scrollMeds,
                      padding: const EdgeInsets.only(right: 10),
                      itemCount: lista.length,
                      itemBuilder: (_, i) => _itemMed(lista[i]),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _itemMed(MedicamentoItem m) {
    final seleccionado = _med?.id == m.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: seleccionado
            ? (_oscuro
                  ? Paleta.lima.withValues(alpha: 0.18)
                  : Paleta.marino.withValues(alpha: 0.10))
            : (_oscuro ? _verdeOscuro : _tarjeta),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: seleccionado
                ? (_oscuro ? Paleta.lima : Paleta.marino)
                : _linea,
            width: seleccionado ? 1.8 : 1,
          ),
        ),
        child: ListTile(
          onTap: () => setState(() => _med = m),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: seleccionado
                  ? (_oscuro ? Paleta.lima : Paleta.marino)
                  : Paleta.lima.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              seleccionado ? Icons.check_rounded : Icons.medication_outlined,
              color: seleccionado && !_oscuro ? Colors.white : Paleta.marino,
              size: 22,
            ),
          ),
          title: Text(
            m.nombre,
            style: GoogleFonts.atkinsonHyperlegible(
              color: _texto,
              fontSize: 15,
              fontWeight: seleccionado ? FontWeight.bold : FontWeight.w600,
            ),
          ),
          trailing: seleccionado
              ? const Icon(Icons.check_circle_rounded, color: Paleta.lima)
              : Icon(Icons.circle_outlined, color: _secundario, size: 20),
        ),
      ),
    );
  }

  Widget _medicamentoSeleccionado() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Paleta.lima.withValues(alpha: 0.18),
            Paleta.lima.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Paleta.lima.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.medication_outlined, color: Paleta.lima, size: 25),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Medicamento seleccionado',
                  style: GoogleFonts.atkinsonHyperlegible(
                    color: _secundario,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _med!.nombre,
                  style: GoogleFonts.oswald(
                    color: _texto,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Quitar selecciÃƒÆ’Ã‚Â³n',
            onPressed: () => setState(() => _med = null),
            icon: Icon(Icons.close_rounded, color: _secundario),
          ),
        ],
      ),
    );
  }

  Widget _botonDisponibilidad(bool disponible) {
    final habilitado = _med != null && !_enviando;

    return SizedBox(
      width: double.infinity,
      child: disponible
          ? FilledButton.icon(
              onPressed: habilitado ? () => _enviarDisponibilidad(true) : null,
              icon: _enviando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Paleta.marino,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline_rounded),
              label: Text(_enviando ? 'Enviando...' : 'SÃƒÆ’Ã‚Â­ hay'),
              style: FilledButton.styleFrom(
                backgroundColor: Paleta.lima,
                foregroundColor: Paleta.marino,
                padding: const EdgeInsets.symmetric(vertical: 17),
                textStyle: GoogleFonts.oswald(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            )
          : OutlinedButton.icon(
              onPressed: habilitado ? () => _enviarDisponibilidad(false) : null,
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('No hay'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Paleta.rojoNoDisponible,
                side: BorderSide(
                  color: Paleta.rojoNoDisponible.withValues(alpha: 0.65),
                ),
                padding: const EdgeInsets.symmetric(vertical: 17),
                textStyle: GoogleFonts.oswald(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
    );
  }

  Widget _botonEnviar() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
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
        label: Text(_enviando ? 'Enviando reporte...' : 'Enviar reporte'),
        style: FilledButton.styleFrom(
          backgroundColor: Paleta.lima,
          foregroundColor: Paleta.marino,
          padding: const EdgeInsets.symmetric(vertical: 17),
          textStyle: GoogleFonts.oswald(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Widget _iconoSeccion(IconData icono) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Paleta.lima.withValues(alpha: 0.17),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icono, color: Paleta.lima, size: 23),
    );
  }

  Widget _mensajeEstado(String mensaje) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _tarjeta,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _linea),
      ),
      child: Text(
        mensaje,
        style: GoogleFonts.atkinsonHyperlegible(color: _secundario),
      ),
    );
  }
}

class _OpcionTipo extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool seleccionado;
  final bool oscuro;
  final VoidCallback onTap;

  const _OpcionTipo({
    required this.icono,
    required this.texto,
    required this.seleccionado,
    required this.oscuro,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fondo = seleccionado
        ? (oscuro ? Paleta.lima : Paleta.marino)
        : (oscuro ? Paleta.carbonTarjeta : Colors.white);

    final frente = seleccionado
        ? (oscuro ? Paleta.marino : Colors.white)
        : (oscuro ? Paleta.carbonTexto : Paleta.marino);

    final borde = seleccionado
        ? (oscuro ? Paleta.lima : Paleta.marino)
        : (oscuro ? Paleta.carbonLinea : Paleta.marino.withValues(alpha: 0.13));

    return Material(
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
          constraints: const BoxConstraints(minHeight: 125),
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
                      width: 43,
                      height: 43,
                      decoration: BoxDecoration(
                        color: seleccionado
                            ? (oscuro
                                  ? Paleta.marino.withValues(alpha: 0.10)
                                  : Colors.white.withValues(alpha: 0.14))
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
                const SizedBox(height: 13),
                Text(
                  texto,
                  style: GoogleFonts.oswald(
                    color: frente,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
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
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ],
    );
  }
}

/// Escamas irregulares distribuidas en los laterales.
/// Conserva el mismo patrÃƒÆ’Ã‚Â³n orgÃƒÆ’Ã‚Â¡nico usado en MedicamentosSedeScreen.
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
