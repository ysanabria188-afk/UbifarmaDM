import 'package:flutter/material.dart';
import 'sedes_empresa_screen.dart';

class EmpresasScreen extends StatelessWidget {
  const EmpresasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBE6),
      appBar: AppBar(
        backgroundColor: const Color(0xFF020F36),
        foregroundColor: Colors.white,
        title: const Text('Sedes', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _EmpresaCard(clave: 'audifarma', nombre: 'Audifarma'),
          SizedBox(height: 12),
          _EmpresaCard(clave: 'cruzverde', nombre: 'Cruz Verde'),
        ],
      ),
    );
  }
}

class _EmpresaCard extends StatelessWidget {
  final String clave; // lo que está guardado en Firestore: audifarma | cruzverde
  final String nombre; // lo que se ve en pantalla
  const _EmpresaCard({required this.clave, required this.nombre});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SedesEmpresaScreen(empresa: clave, nombreEmpresa: nombre),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF020F36), width: 1.5),
        ),
        child: Row(
          children: [
            const Icon(Icons.local_pharmacy, size: 32, color: Color(0xFF020F36)),
            const SizedBox(width: 16),
            Expanded(
              child: Text('Sedes $nombre',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
