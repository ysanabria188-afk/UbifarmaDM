import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class PerfilScreen extends StatelessWidget {
  const PerfilScreen({super.key});

  Future<void> _cerrarSesion(BuildContext context) async {
    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Cerrar sesión?'),
        content: const Text('Tendrás que volver a iniciar sesión para reportar.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Cerrar sesión')),
        ],
      ),
    );
    if (salir == true && context.mounted) {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: Paleta.periwinkle,
                    foregroundColor: Paleta.marino,
                    child: Icon(Icons.person, size: 36),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mi cuenta', style: t.titleMedium),
                        Text('Sesión iniciada', style: t.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: modoTema,
              builder: (context, modo, child) => SwitchListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                secondary: const Icon(Icons.dark_mode),
                title: const Text('Modo oscuro'),
                subtitle: const Text('Fondo oscuro con el mismo contraste alto'),
                value: modo == ThemeMode.dark,
                onChanged: (v) =>
                    modoTema.value = v ? ThemeMode.dark : ThemeMode.light,
              ),
            ),
          ),
          const Card(
            child: ListTile(
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              leading: Icon(Icons.text_fields),
              title: Text('Tamaño de letra'),
              subtitle: Text(
                  'UbiFarma respeta el tamaño de letra de tu celular. Cámbialo en Configuración › Pantalla.'),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _cerrarSesion(context),
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
        ],
      ),
    );
  }
}