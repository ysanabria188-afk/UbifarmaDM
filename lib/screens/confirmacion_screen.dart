import 'package:flutter/material.dart';
import '../data/datos.dart';

class ConfirmacionScreen extends StatelessWidget {
  final Sede sede;
  const ConfirmacionScreen({super.key, required this.sede});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, size: 100, color: Colors.green.shade700),
                const SizedBox(height: 16),
                const Text('¡Gracias por reportar!',
                    style:
                        TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                    'Tu reporte ya ayuda a otras personas a decidir si ir a ${sede.nombre}.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Volver a la sede'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}