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
          ...tiposReporte.map((tp) {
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
          ],
        ),
      );
    }
  }