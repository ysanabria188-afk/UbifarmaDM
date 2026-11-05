import 'package:flutter/material.dart';
import '../../data/services/datos.dart';
import '../theme/app_theme.dart';
import '../widgets/estado_chip.dart';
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
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final lista = sedes.where((s) {
      final coincide = s.nombre.toLowerCase().contains(_q) ||
          s.gestora.toLowerCase().contains(_q);
      final estadoOk = _filtro == 'todas' || s.estado == _filtro;
      return coincide && estadoOk;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Sedes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SearchBar(
              hintText: 'Buscar sede o gestora',
              leading: const Icon(Icons.search),
              onChanged: (v) => setState(() => _q = v.trim().toLowerCase()),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: _filtros.entries.map((e) {
                  final sel = _filtro == e.key;
                  return ChoiceChip(
                    label: Text(e.value),
                    selected: sel,
                    showCheckmark: true,
                    checkmarkColor: Paleta.marino,
                    selectedColor: Paleta.lima,
                    backgroundColor: c.surface,
                    labelStyle: t.labelLarge
                        ?.copyWith(color: sel ? Paleta.marino : c.onSurface),
                    side: BorderSide(color: c.onSurface, width: sel ? 2.5 : 1.5),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 8),
                    onSelected: (_) => setState(() => _filtro = e.key),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: lista.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.search_off, size: 48),
                          const SizedBox(height: 8),
                          Text('No encontramos sedes con ese filtro',
                              textAlign: TextAlign.center,
                              style: t.bodyLarge),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: lista.length,
                    itemBuilder: (_, i) {
                      final s = lista[i];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: MergeSemantics(
                          child: InkWell(
                            onTap: () async {
                              await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (_) =>
                                          DetalleSedeScreen(sede: s)));
                              if (mounted) setState(() {});
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: Text(s.nombre,
                                              style: t.titleMedium)),
                                      const SizedBox(width: 8),
                                      EstadoChip(estado: s.estado),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(s.gestora, style: t.bodyMedium),
                                  Text(s.horario, style: t.bodyMedium),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(Icons.update,
                                          size: 20,
                                          color: c.onSurfaceVariant),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(_ultimoReporte(s),
                                            style: t.bodySmall?.copyWith(
                                                color: c.onSurfaceVariant)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}