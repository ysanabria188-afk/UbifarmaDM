import 'package:flutter/material.dart';
import '../../data/services/datos.dart';
import '../theme/app_theme.dart';

class ConfirmacionScreen extends StatelessWidget {
  final Sede sede;
  const ConfirmacionScreen({super.key, required this.sede});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Paleta.lima,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.onSurface, width: 3),
                      ),
                      child: const Icon(Icons.check,
                          size: 72, color: Paleta.marino),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text('¡Gracias por reportar!',
                        textAlign: TextAlign.center,
                        style: t.headlineMedium),
                  ),
                  const SizedBox(height: 12),
                  Text(
                      'Tu reporte ya ayuda a otras personas a decidir si ir a ${sede.nombre}.',
                      textAlign: TextAlign.center,
                      style: t.bodyLarge),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  'Tu reporte ya aparece en el hilo de la sede')),
                        );
                        Navigator.pop(context);
                      },
                      child: const Text('Volver a la sede'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}