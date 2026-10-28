import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import '../data/medicamento.dart';
import '../data/medicamentos_service.dart';
import '../data/sede.dart';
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
        actions: [
          // Solo aparece cuando corres la app en modo desarrollo
          if (kDebugMode)
            IconButton(
              tooltip: 'Cargar lista inicial',
              icon: const Icon(Icons.cloud_upload),
              onPressed: _sembrar,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _agregar(_busqueda),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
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
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 90),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              catalogoVacio
                  ? 'Aún no hay medicamentos en la lista'
                  : texto.isNotEmpty
                      ? 'No encontramos "$texto"'
                      : 'No hay medicamentos con ese filtro',
              textAlign: TextAlign.center,
            ),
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
        onTap: () => _preguntar(m),
        leading: CircleAvatar(
          backgroundColor: hay ? Paleta.lima : const Color(0xFF9B1C1C),
          child: Icon(hay ? Icons.check : Icons.close,
              color: hay ? Paleta.marino : Colors.white),
        ),
        title: Text(m.nombre),
        subtitle: Text(d == null
            ? 'Disponible · sin reportes todavía'
            : '${hay ? 'Disponible' : 'No disponible'} · ${d.fechaTexto}'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  void _preguntar(MedicamentoItem m) {
    showModalBottomSheet(
      context: context,
      builder: (sheetCtx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('¿Hay ${m.nombre} en ${widget.sede.nombre}?',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            const Text('Tu reporte actualiza la disponibilidad para todos.'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.check),
                label: const Text('Sí hay'),
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  _reportar(m, true);
                },
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.close),
                label: const Text('No hay'),
                onPressed: () {
                  Navigator.pop(sheetCtx);
                  _reportar(m, false);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reportar(MedicamentoItem m, bool disponible) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _service.reportarDisponibilidad(
          sede: widget.sede, med: m, disponible: disponible);
      messenger.showSnackBar(
          const SnackBar(content: Text('¡Gracias! Disponibilidad actualizada')));
    } catch (e) {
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
      final creado = await _service.agregarMedicamento(nombre);
      messenger.showSnackBar(SnackBar(
        content: Text(creado
            ? '"$nombre" agregado. Aparece disponible en todas las sedes'
            : '"$nombre" ya estaba en la lista'),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('No se pudo agregar: $e')));
    }
  }

  // Carga una lista inicial (solo en modo desarrollo, una vez)
  Future<void> _sembrar() async {
    final messenger = ScaffoldMessenger.of(context);
    const iniciales = [
      'Acetaminofén 500 mg',
      'Ibuprofeno 400 mg',
      'Losartán 50 mg',
      'Metformina 850 mg',
      'Enalapril 20 mg',
      'Amlodipino 5 mg',
      'Atorvastatina 20 mg',
      'Omeprazol 20 mg',
      'Levotiroxina 100 mcg',
      'Salbutamol inhalador',
      'Loratadina 10 mg',
      'Hidroclorotiazida 25 mg',
      'Aspirina 100 mg',
      'Insulina glargina',
      'Carvedilol 6,25 mg',
    ];
    try {
      for (final n in iniciales) {
        await _service.agregarMedicamento(n);
      }
      messenger.showSnackBar(
          const SnackBar(content: Text('Lista inicial cargada')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }
}
