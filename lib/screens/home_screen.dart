import 'package:flutter/material.dart';
import '../data/datos.dart';
import '../widgets/estado_chip.dart';
import 'detalle_sede_screen.dart';
import 'login_screen.dart';
import 'testimonios_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final lista = sedes
        .where((s) =>
            s.nombre.toLowerCase().contains(_q) ||
            s.gestora.toLowerCase().contains(_q))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sedes'),
        actions: [
          IconButton(
            tooltip: 'Testimonios',
            icon: const Icon(Icons.forum),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const TestimoniosScreen())),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const LoginScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SearchBar(
              hintText: 'Buscar sede o gestora',
              leading: const Icon(Icons.search),
              onChanged: (v) => setState(() => _q = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: lista.isEmpty
                ? const Center(child: Text('Sin resultados'))
                : ListView.builder(
                    itemCount: lista.length,
                    itemBuilder: (_, i) {
                      final s = lista[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        child: ListTile(
                          minVerticalPadding: 14,
                          title: Text(s.nombre,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)),
                          subtitle: Text('${s.gestora}\n${s.horario}'),
                          isThreeLine: true,
                          trailing: EstadoChip(estado: s.estado),
                          onTap: () async {
                            await Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        DetalleSedeScreen(sede: s)));
                            setState(() {});
                          },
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