import 'package:flutter/material.dart';
import '../data/datos.dart';
import '../widgets/estado_chip.dart';
import 'nuevo_reporte_screen.dart';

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

  @override
  Widget build(BuildContext context) {
    final s = widget.sede;
    return Scaffold(
      appBar: AppBar(title: Text(s.nombre)),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Reportar'),
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => NuevoReporteScreen(sede: s)));
          setState(() {});
        },
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Estado actual',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              EstadoChip(estado: s.estado),
            ],
          ),
          const SizedBox(height: 8),
          Text('Dirección: ${s.direccion}'),
          Text('Horario: ${s.horario}'),
          Text('Gestora: ${s.gestora}'),
          const Divider(height: 32),
          const Text('Hilo de reportes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (s.reportes.isEmpty)
            const Text('Aún no hay reportes. ¡Sé el primero en reportar!'),
          ...s.reportes.reversed.map((r) => Card(
                child: ListTile(
                  leading: Icon(_icono(r.tipo)),
                  title: Text(_titulo(r.tipo)),
                  subtitle: Text(
                      '${r.detalle}${r.esperaMin > 0 ? '\nEspera: ${r.esperaMin} min' : ''}\n${hace(r.fecha)}'),
                  isThreeLine: true,
                ),
              )),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}