import 'package:flutter/material.dart';
import '../../data/services/datos.dart';

class TestimoniosScreen extends StatelessWidget {
  const TestimoniosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Testimonios')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: testimonios.length,
        itemBuilder: (_, i) {
          final t = testimonios[i];
          return Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text('${t.autor} · ${t.sede}'),
              subtitle: Text(t.texto),
              isThreeLine: true,
            ),
          );
        },
      ),
    );
  }
}