import 'package:flutter/material.dart';
import 'sedes_empresa_screen.dart';

class EmpresasScreen extends StatelessWidget {
  const EmpresasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Sedes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Elige una empresa para ver sus sedes y su estado.',
              style: t.bodyLarge),
          const SizedBox(height: 16),
          const _EmpresaCard(clave: 'audifarma', nombre: 'Audifarma'),
          const SizedBox(height: 12),
          const _EmpresaCard(clave: 'cruzverde', nombre: 'Cruz Verde'),
        ],
      ),
    );
  }
}

class _EmpresaCard extends StatelessWidget {
  final String clave; // lo guardado en Firestore: audifarma | cruzverde
  final String nombre; // lo que se ve en pantalla
  const _EmpresaCard({required this.clave, required this.nombre});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        label: 'Ver sedes de $nombre',
        excludeSemantics: true,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  SedesEmpresaScreen(empresa: clave, nombreEmpresa: nombre),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                const Icon(Icons.local_pharmacy, size: 32),
                const SizedBox(width: 16),
                Expanded(child: Text('Sedes $nombre', style: t.titleMedium)),
                const Icon(Icons.chevron_right, size: 28),
              ],
            ),
          ),
        ),
      ),
    );
  }
}