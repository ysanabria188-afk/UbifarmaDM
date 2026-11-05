import 'package:flutter/material.dart';
import '../../data/local/datos.dart';
import '../components/estado_chip.dart';
import '../reportes/nuevo_reporte_screen.dart';

class DetalleSedeScreen extends StatefulWidget {
  final Sede sede;
  const DetalleSedeScreen({super.key, required this.sede});
  @override
  State<DetalleSedeScreen> createState() => _DetalleSedeScreenState();
}

class _DetalleSedeScreenState extends State<DetalleSedeScreen> {
  IconData _icono(String t) => switch (t) {
        'falta_medicamento' => Icons.medication,
        'queja' => Icons.report,
        'lleno' => Icons.groups,
        'demorado' => Icons.schedule,
        _ => Icons.check_circle,
      };

  String _titulo(String t) => switch (t) {
        'falta_medicamento' => 'Falta de medicamento',
        'queja' => 'Queja',
        'lleno' => 'Sede llena',
        'demorado' => 'Demorado',
        _ => 'Todo normal',
      };

  Widget _dato(IconData icono, String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(texto)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sede;
    final t = Theme.of(context).textTheme;
    final reportes = [...s.reportes]
      ..sort((a, b) => b.fecha.compareTo(a.fecha));

    return Scaffold(
      appBar: AppBar(title: Text(s.nombre)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Reportar'),
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => NuevoReporteScreen(sede: s)));
          if (mounted) setState(() {});
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                            header: true,
                            child: Text('Estado actual', style: t.titleMedium)),
                      ),
                      EstadoChip(estado: s.estado),
                    ],
                  ),
                  _dato(Icons.place, s.direccion),
                  _dato(Icons.schedule, s.horario),
                  _dato(Icons.business, s.gestora),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
              header: true, child: Text('Hilo de reportes', style: t.titleMedium)),
          const SizedBox(height: 8),
          if (reportes.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Aún no hay reportes. ¡Sé el primero en reportar!'),
              ),
            ),
          ...reportes.map((r) => Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(child: Icon(_icono(r.tipo))),
                  title: Text(_titulo(r.tipo)),
                  subtitle: Text(
                      '${r.detalle}${r.esperaMin > 0 ? '\nEspera: ${r.esperaMin} min' : ''}\n${hace(r.fecha)}'),
                  isThreeLine: true,
                ),
              )),
        ],
      ),
    );
  }
}