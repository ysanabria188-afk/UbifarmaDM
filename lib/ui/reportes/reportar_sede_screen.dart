import 'package:flutter/material.dart';
import '../../data/local/models/medicamento.dart';
import '../../data/services/medicamentos_service.dart';
import '../../data/local/models/sede.dart';
import '../../data/services/sede_service.dart';
import '../../data/local/models/tipos_reporte.dart';
import '../theme/app_theme.dart';
 
// Opción especial: medicamentos de la sede (marcar si hay o no hay, y agregar nuevos).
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
      errDetalle = 'Cuéntanos qué pasó';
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
        esperaMin:
            (tipo == 'demorado' || tipo == 'lleno') ? _espera.round() : 0,
      );
      navigator.pop();
      messenger.showSnackBar(
          const SnackBar(content: Text('¡Gracias por reportar!')));
    } catch (e) {
      if (mounted) setState(() => _enviando = false);
      messenger.showSnackBar(
          SnackBar(content: Text('No se pudo enviar el reporte: $e')));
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
          sede: widget.sede, med: med, disponible: disponible);
      navigator.pop();
      messenger.showSnackBar(
          const SnackBar(content: Text('¡Gracias! Disponibilidad actualizada')));
    } catch (e) {
      if (mounted) setState(() => _enviando = false);
      messenger.showSnackBar(
          SnackBar(content: Text('No se pudo enviar: $e')));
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
            labelText: 'Nombre y presentación',
            helperText: 'Ej: Losartán 50 mg',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dctx, texto.trim()),
              child: const Text('Agregar')),
        ],
      ),
    );
    if (nombre == null || nombre.length < 2) return;
    try {
      final creado = await _medService.agregarMedicamento(nombre);
      messenger.showSnackBar(SnackBar(
        content: Text(creado
            ? '"$nombre" agregado. Aparece disponible en todas las sedes'
            : '"$nombre" ya estaba en la lista'),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo agregar: $e')));
    }
  }
 
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final ancho = ((MediaQuery.sizeOf(context).width - 32 - 12) / 2)
        .clamp(140.0, 260.0)
        .toDouble();
    final conEspera = _tipo == 'demorado' || _tipo == 'lleno';
    final detalleObligatorio = _tipo == 'queja';
    final esDisponibilidad = _tipo == _tipoDisponibilidad;
 
    final opciones = <(String, String, IconData)>[
      ...tiposReporte.where((e) => e.$1 != 'falta_medicamento'),
      (_tipoDisponibilidad, 'Medicamentos de esta sede', Icons.medication),
    ];
 
    return Scaffold(
      appBar: AppBar(title: Text('Reportar en ${widget.sede.nombre}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('¿Qué quieres reportar?', style: t.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: opciones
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
          if (esDisponibilidad) ...[
            const SizedBox(height: 24),
            _selectorMedicamento(),
            const SizedBox(height: 16),
            if (_med != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('¿Hay ${_med!.nombre} en ${widget.sede.nombre}?',
                    style: t.titleSmall),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (_med == null || _enviando)
                    ? null
                    : () => _enviarDisponibilidad(true),
                icon: const Icon(Icons.check),
                label: const Text('Sí hay'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: (_med == null || _enviando)
                    ? null
                    : () => _enviarDisponibilidad(false),
                icon: const Icon(Icons.close),
                label: const Text('No hay'),
              ),
            ),
          ] else ...[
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
                onChanged: (v) => setState(() => _espera = v),
              ),
            ],
            const SizedBox(height: 20),
            TextField(
              controller: _detalle,
              maxLines: 3,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: decoracionCampo(
                context,
                etiqueta:
                    detalleObligatorio ? 'Detalle' : 'Detalle (opcional)',
                ayuda:
                    'Ej: fila hasta la puerta. No incluyas datos personales ni de tu fórmula',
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
        ],
      ),
    );
  }
 
  Widget _selectorMedicamento() {
    final t = Theme.of(context).textTheme;
    // Alto de la lista: más grande que antes, se ajusta al tamaño de la pantalla.
    final alto = (MediaQuery.sizeOf(context).height * 0.45)
        .clamp(280.0, 460.0)
        .toDouble();
    return StreamBuilder<List<MedicamentoItem>>(
      stream: _catalogo,
      builder: (context, snap) {
        if (snap.hasError) return Text('Error: ${snap.error}');
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final q = normalizarTexto(_busquedaMed);
        final lista = snap.data!
            .where((m) => q.isEmpty || normalizarTexto(m.nombre).contains(q))
            .toList();
        final texto = _busquedaMed.trim();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('¿De qué medicamento?', style: t.titleSmall),
                ),
                OutlinedButton.icon(
                  onPressed: () => _agregar(_busquedaMed),
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              onChanged: (v) => setState(() => _busquedaMed = v),
              decoration: const InputDecoration(
                hintText: 'Buscar medicamento',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            if (lista.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(snap.data!.isEmpty
                        ? 'Aún no hay medicamentos en la lista'
                        : 'No encontramos "$texto"'),
                    if (texto.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => _agregar(texto),
                        icon: const Icon(Icons.add),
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
                    padding: const EdgeInsets.only(right: 12),
                    itemCount: lista.length,
                    itemBuilder: (_, i) => _itemMed(lista[i]),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
 
  Widget _itemMed(MedicamentoItem m) {
    final c = Theme.of(context).colorScheme;
    final sel = _med?.id == m.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: sel ? Paleta.lima : c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.onSurface, width: sel ? 3 : 1.5),
        ),
        child: ListTile(
          onTap: () => setState(() => _med = m),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          leading: Icon(
            sel ? Icons.check_circle : Icons.circle_outlined,
            color: sel ? Paleta.marino : c.onSurface,
          ),
          title: Text(
            m.nombre,
            style: TextStyle(color: sel ? Paleta.marino : c.onSurface),
          ),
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
    return Material(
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
                    if (seleccionado) Icon(Icons.check_circle, color: frente),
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
    );
  }
}
 