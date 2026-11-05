import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        color: Paleta.lima,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Paleta.marino, width: 3),
                      ),
                      child: const Icon(Icons.local_pharmacy,
                          size: 48, color: Paleta.marino),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Semantics(
                    header: true,
                    child: Text('UbiFarma', style: t.headlineMedium),
                  ),
                  const SizedBox(height: 8),
                  Text('Sabe cómo está tu sede antes de salir de casa.',
                      style: t.titleMedium),
                  const SizedBox(height: 28),
                  const _Beneficio(
                      icono: Icons.groups,
                      texto: 'Mira si la sede está llena o demorada.'),
                  const _Beneficio(
                      icono: Icons.medication,
                      texto: 'Consulta qué medicamentos están faltando.'),
                  const _Beneficio(
                      icono: Icons.forum,
                      texto: 'Comparte tu experiencia con la comunidad.'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen())),
                      child: const Text('Comenzar'),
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

class _Beneficio extends StatelessWidget {
  final IconData icono;
  final String texto;
  const _Beneficio({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: CircleAvatar(radius: 24, child: Icon(icono)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child:
                  Text(texto, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ),
        ],
      ),
    );
  }
}