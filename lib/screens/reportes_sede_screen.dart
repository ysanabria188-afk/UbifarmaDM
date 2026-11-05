import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/reporte_sede.dart';
import '../data/sede.dart';
import '../data/sede_service.dart';
import '../data/tipos_reporte.dart';
import '../theme/app_theme.dart';
import 'medicamentos_sede_screen.dart';

class ReportesSedeScreen extends StatefulWidget {
  final Sede sede;
  const ReportesSedeScreen({super.key, required this.sede});

  @override
  State<ReportesSedeScreen> createState() => _ReportesSedeScreenState();
}

class _ReportesSedeScreenState extends State<ReportesSedeScreen> {
  late final Stream<List<ReporteSede>> _stream;
  String? _tipoSel;

  @override
  void initState() {
    super.initState();
    _stream = SedesService().reportesDeSede(widget.sede.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reportes · ${widget.sede.nombre}')),
      body: StreamBuilder<List<ReporteSede>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final todos = snap.data!;
          return _tipoSel == null ? _elegirTipo(todos) : _listaDeTipo(todos);
        },
      ),
    );
  }

  Widget _elegirTipo(List<ReporteSede> todos) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('¿Qué tipo de reporte quieres ver?', style: t.titleMedium),
        const SizedBox(height: 12),
        _TarjetaTipo(
          icono: Icons.medication,
          texto: 'Medicamentos de esta sede',
          cuantos: null,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => MedicamentosSedeScreen(sede: widget.sede)),
          ),
        ),
        ...tiposReporte.where((tp) => tp.$1 != 'falta_medicamento').map((tp) {
          final cuantos = todos.where((r) => r.tipo == tp.$1).length;
          return _TarjetaTipo(
            icono: tp.$3,
            texto: tp.$2,
            cuantos: cuantos,
            onTap: () => setState(() => _tipoSel = tp.$1),
          );
        }),
      ],
    );
  }

  Widget _listaDeTipo(List<ReporteSede> todos) {
    final t = Theme.of(context).textTheme;
    final lista = todos.where((r) => r.tipo == _tipoSel).toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
          child: Row(
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _tipoSel = null),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Otros tipos'),
              ),
              const Spacer(),
              Text(etiquetaTipo(_tipoSel!), style: t.titleMedium),
            ],
          ),
        ),
        Expanded(
          child: lista.isEmpty
              ? const Center(child: Text('Aún no hay reportes de este tipo'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: lista.length,
                  itemBuilder: (_, i) => _ItemReporte(r: lista[i]),
                ),
        ),
      ],
    );
  }
}

class _TarjetaTipo extends StatelessWidget {
  final IconData icono;
  final String texto;
  final int? cuantos;
  final VoidCallback onTap;
  const _TarjetaTipo({
    required this.icono,
    required this.texto,
    required this.cuantos,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.onSurface, width: 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icono, size: 30),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(texto,
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                if (cuantos != null) ...[
                  Text('$cuantos',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                ],
                const Icon(Icons.chevron_right),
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
  const _ItemReporte({required this.r});

  // Solo el autor del reporte ve las opciones de editar y borrar.
  bool get _esMio =>
      r.userId.isNotEmpty &&
      r.userId == FirebaseAuth.instance.currentUser?.uid;

  void _editar(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _EditarReporteSheet(r: r),
    );
  }

  Future<void> _borrar(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dctx) => AlertDialog(
        title: const Text('Borrar reporte'),
        content: const Text(
            '¿Seguro que quieres borrar este reporte? No se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(dctx, true),
              child: const Text('Borrar')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await SedesService().borrarReporte(r);
      messenger.showSnackBar(const SnackBar(content: Text('Reporte borrado')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo borrar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.onSurface, width: 1.5),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Paleta.lima,
            child: Icon(iconoTipo(r.tipo), color: Paleta.marino),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etiquetaTipo(r.tipo), style: t.titleSmall),
                if (r.detalle.isNotEmpty) Text(r.detalle),
                if (r.esperaMin > 0) Text('Espera: ${r.esperaMin} min'),
                Text(r.fechaTexto, style: t.bodySmall),
              ],
            ),
          ),
          if (_esMio)
            PopupMenuButton<String>(
              tooltip: 'Opciones',
              onSelected: (v) {
                if (v == 'editar') _editar(context);
                if (v == 'borrar') _borrar(context);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'editar',
                  child: Row(children: [
                    Icon(Icons.edit, size: 20),
                    SizedBox(width: 8),
                    Text('Editar'),
                  ]),
                ),
                PopupMenuItem(
                  value: 'borrar',
                  child: Row(children: [
                    Icon(Icons.delete, size: 20),
                    SizedBox(width: 8),
                    Text('Borrar'),
                  ]),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EditarReporteSheet extends StatefulWidget {
  final ReporteSede r;
  const _EditarReporteSheet({required this.r});

  @override
  State<_EditarReporteSheet> createState() => _EditarReporteSheetState();
}

class _EditarReporteSheetState extends State<_EditarReporteSheet> {
  late String _tipo = widget.r.tipo;
  late double _espera = widget.r.esperaMin.clamp(0, 240).toDouble();
  late final TextEditingController _detalle =
      TextEditingController(text: widget.r.detalle);
  String? _errorDetalle;
  bool _guardando = false;

  @override
  void dispose() {
    _detalle.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    final texto = _detalle.text.trim();
    if (_tipo == 'queja' && texto.isEmpty) {
      setState(() => _errorDetalle = 'Cuéntanos qué pasó');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _errorDetalle = null;
      _guardando = true;
    });
    try {
      await SedesService().editarReporte(
        reporte: widget.r,
        tipo: _tipo,
        detalle: texto,
        esperaMin:
            (_tipo == 'demorado' || _tipo == 'lleno') ? _espera.round() : 0,
      );
      navigator.pop();
      messenger
          .showSnackBar(const SnackBar(content: Text('Reporte actualizado')));
    } catch (e) {
      if (mounted) setState(() => _guardando = false);
      messenger.showSnackBar(SnackBar(content: Text('No se pudo guardar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final conEspera = _tipo == 'demorado' || _tipo == 'lleno';
    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Editar reporte', style: t.titleMedium),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: tiposReporte
                  .where((e) => e.$1 != 'falta_medicamento')
                  .map((e) => ChoiceChip(
                        label: Text(e.$2),
                        selected: _tipo == e.$1,
                        selectedColor: Paleta.lima,
                        onSelected: (_) => setState(() => _tipo = e.$1),
                      ))
                  .toList(),
            ),
            if (conEspera) ...[
              const SizedBox(height: 16),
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
            const SizedBox(height: 16),
            TextField(
              controller: _detalle,
              maxLines: 3,
              maxLength: 200,
              textCapitalization: TextCapitalization.sentences,
              decoration: decoracionCampo(
                context,
                etiqueta: _tipo == 'queja' ? 'Detalle' : 'Detalle (opcional)',
                ayuda: 'No incluyas datos personales ni de tu fórmula',
              ).copyWith(errorText: _errorDetalle),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _guardando ? null : _guardar,
                icon: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Icon(Icons.save),
                label: Text(_guardando ? 'Guardando...' : 'Guardar cambios'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}