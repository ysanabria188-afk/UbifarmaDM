import 'package:flutter/material.dart';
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
  late final Stream<List<MedicamentoItem>> _catalogo;
  late final Stream<Map<String, DisponibilidadMed>> _disp;
  String _busqueda = '';
  String _filtro = 'todos'; // todos | disponibles | no
 
  @override
  void initState() {
    super.initState();
    _catalogo = _service.catalogo();
    _disp = _service.disponibilidadDeSede(widget.sede.id);
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Medicamentos · ${widget.sede.nombre}'),
      ),
      body: StreamBuilder<List<MedicamentoItem>>(
        stream: _catalogo,
        builder: (context, s1) {
          if (s1.hasError) return Center(child: Text('Error: ${s1.error}'));
          if (!s1.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return StreamBuilder<Map<String, DisponibilidadMed>>(
            stream: _disp,
            builder: (context, s2) {
              if (s2.hasError) return Center(child: Text('Error: ${s2.error}'));
              if (!s2.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return _contenido(s1.data!, s2.data!);
            },
          );
        },
      ),
    );
  }
 
  Widget _contenido(
      List<MedicamentoItem> todos, Map<String, DisponibilidadMed> disp) {
    final q = normalizarTexto(_busqueda);
    final lista = todos.where((m) {
      final hay = disp[m.id]?.disponible ?? true;
      final okFiltro = _filtro == 'todos' ||
          (_filtro == 'disponibles' && hay) ||
          (_filtro == 'no' && !hay);
      final okTexto = q.isEmpty || normalizarTexto(m.nombre).contains(q);
      return okFiltro && okTexto;
    }).toList();
 
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            onChanged: (v) => setState(() => _busqueda = v),
            decoration: const InputDecoration(
              hintText: 'Buscar medicamento',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _chip('todos', 'Todos'),
              _chip('disponibles', 'Disponibles'),
              _chip('no', 'No disponibles'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Información colaborativa. Si no hay reportes, se muestra como disponible. Confirma con la sede antes de ir.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: lista.isEmpty
              ? _sinResultados(todos.isEmpty)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  itemCount: lista.length,
                  itemBuilder: (_, i) => _item(lista[i], disp[lista[i].id]),
                ),
        ),
      ],
    );
  }
 
  Widget _chip(String valor, String texto) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(texto),
        selected: _filtro == valor,
        selectedColor: Paleta.lima,
        onSelected: (_) => setState(() => _filtro = valor),
      ),
    );
  }
 
  Widget _sinResultados(bool catalogoVacio) {
    final texto = _busqueda.trim();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          catalogoVacio
              ? 'Aún no hay medicamentos en la lista'
              : texto.isNotEmpty
                  ? 'No encontramos "$texto"'
                  : 'No hay medicamentos con ese filtro',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
 
  Widget _item(MedicamentoItem m, DisponibilidadMed? d) {
    final c = Theme.of(context).colorScheme;
    final hay = d?.disponible ?? true;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.onSurface, width: 1.5),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: hay ? Paleta.lima : const Color(0xFF9B1C1C),
          child: Icon(hay ? Icons.check : Icons.close,
              color: hay ? Paleta.marino : Colors.white),
        ),
        title: Text(m.nombre),
        subtitle: Text(d == null
            ? 'Disponible · sin reportes todavía'
            : '${hay ? 'Disponible' : 'No disponible'} · ${d.fechaTexto}'),
      ),
    );
  }
}