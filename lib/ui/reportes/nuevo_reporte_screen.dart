import 'package:flutter/material.dart';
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
    ('normal', 'Todo normal', Icons.check_circle),
    ('demorado', 'Demorado', Icons.schedule),
    ('lleno', 'Sede llena', Icons.groups),
    ('falta_medicamento', 'Falta medicamento', Icons.medication),
    ('queja', 'Queja', Icons.report),
  ];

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
      if (tipo == 'falta_medicamento') errDetalle = 'Escribe qué medicamento falta';
      if (tipo == 'queja') errDetalle = 'Cuéntanos qué pasó';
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
    s.reportes.add(Reporte(
        tipo,
        texto.isEmpty ? 'Reporte rápido de un toque' : texto,
        conEspera ? _espera.round() : 0,
        DateTime.now()));
    if (tipo == 'normal' || tipo == 'demorado' || tipo == 'lleno') {
      s.estado = tipo;
    }
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => ConfirmacionScreen(sede: s)));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final ancho = ((MediaQuery.sizeOf(context).width - 32 - 12) / 2)
        .clamp(140.0, 260.0)
        .toDouble();
    final conEspera = _tipo == 'demorado' || _tipo == 'lleno';
    final detalleObligatorio = _tipo == 'falta_medicamento' || _tipo == 'queja';

    return Scaffold(
      appBar: AppBar(title: Text('Reportar en ${widget.sede.nombre}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Semantics(
              header: true,
              child: Text('¿Qué quieres reportar?', style: t.titleMedium)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _tipos
                .map((e) => SizedBox(
                      width: ancho,
                      child: _OpcionTipo(
                        icono: e.$3,
                        texto: e.$2,
                        seleccionado: _tipo == e.$1,
                        onTap: () => setState(() {
                          _tipo = e.$1;
                          _errorTipo = false;
                        }),
                      ),
                    ))
                .toList(),
          ),
          if (_errorTipo)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Icon(Icons.error, color: c.error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Elige una opción para continuar',
                        style: t.bodyMedium?.copyWith(
                            color: c.error, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          if (conEspera) ...[
            const SizedBox(height: 24),
            Text('Tiempo de espera: ${_espera.round()} min',
                style: t.titleSmall),
            Slider(
              value: _espera,
              min: 0,
              max: 240,
              divisions: 16,
              label: '${_espera.round()} min',
              semanticFormatterCallback: (v) => '${v.round()} minutos',
              onChanged: (v) => setState(() => _espera = v),
            ),
          ],
          const SizedBox(height: 20),
          TextField(
            controller: _detalle,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: decoracionCampo(
              context,
              etiqueta: detalleObligatorio ? 'Detalle' : 'Detalle (opcional)',
              ayuda: 'Ej: fila hasta la puerta, no hay losartán',
            ).copyWith(errorText: _errorDetalle),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _enviar,
            icon: _enviando
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                        strokeWidth: 3, color: c.onPrimary),
                  )
                : const Icon(Icons.send),
            label: Text(_enviando ? 'Enviando...' : 'Enviar reporte'),
          ),
        ],
      ),
    );
  }
}

class _OpcionTipo extends StatelessWidget {
  final IconData icono;
  final String texto;
  final bool seleccionado;
  final VoidCallback onTap;
  const _OpcionTipo({
    required this.icono,
    required this.texto,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final fondo = seleccionado ? Paleta.lima : c.surface;
    final frente = seleccionado ? Paleta.marino : c.onSurface;
    return Semantics(
      button: true,
      selected: seleccionado,
      label: texto,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: fondo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.onSurface, width: seleccionado ? 4 : 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 104),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Icon(icono, size: 34, color: frente),
                      if (seleccionado)
                        Icon(Icons.check_circle, color: frente),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(texto,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(color: frente)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}