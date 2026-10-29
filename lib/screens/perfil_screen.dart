import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../data/ajustes.dart';
import '../theme/app_theme.dart';
import 'ayuda_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});
  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  User? get _u => FirebaseAuth.instance.currentUser;

  bool get _conClave =>
      _u?.providerData.any((p) => p.providerId == 'password') ?? false;

  void _aviso(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<bool> _confirmar(String titulo, String texto, String boton) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(boton)),
        ],
      ),
    );
    return r == true;
  }

  Future<void> _cambiarNombre() async {
    final ctl = TextEditingController(text: _u?.displayName ?? '');
    final nuevo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cambiar nombre'),
        content: TextField(
          controller: ctl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: decoracionCampo(ctx, etiqueta: 'Nombre'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, ctl.text.trim()),
              child: const Text('Guardar')),
        ],
      ),
    );
    if (nuevo == null || nuevo.isEmpty) return;
    try {
      await _u?.updateDisplayName(nuevo);
      await _u?.reload();
      if (!mounted) return;
      setState(() {});
      _aviso('Nombre actualizado.');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _aviso('No se pudo cambiar el nombre (${e.code}).');
    }
  }

  Future<void> _cambiarClave() async {
    final correo = _u?.email;
    if (correo == null) return;
    final ok = await _confirmar('Cambiar contraseña',
        'Te enviaremos un enlace a $correo para crear una contraseña nueva.',
        'Enviar enlace');
    if (!ok) return;
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: correo);
      if (!mounted) return;
      _aviso('Enlace enviado. Revisa tu correo.');
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _aviso(e.code == 'network-request-failed'
          ? 'Sin conexión. Inténtalo de nuevo.'
          : 'No se pudo enviar el enlace (${e.code}).');
    }
  }

  Future<void> _eliminarCuenta() async {
    final ok = await _confirmar(
        '¿Eliminar tu cuenta?',
        'Esta acción no se puede deshacer. Perderás el acceso con este correo.',
        'Eliminar');
    if (!ok) return;
    try {
      await _u?.delete();
      // La puerta de sesión de main.dart vuelve sola a Bienvenida.
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _aviso(e.code == 'requires-recent-login'
          ? 'Por seguridad, cierra sesión, vuelve a entrar y repite este paso.'
          : 'No se pudo eliminar la cuenta (${e.code}).');
    }
  }

  Future<void> _cerrarSesion() async {
    final ok = await _confirmar('¿Cerrar sesión?',
        'Tendrás que volver a iniciar sesión para reportar.', 'Cerrar sesión');
    if (ok) await FirebaseAuth.instance.signOut();
  }

  Future<void> _restablecer() async {
    final ok = await _confirmar('Restablecer ajustes',
        'El tema, el tamaño de letra y la accesibilidad volverán a sus valores originales.',
        'Restablecer');
    if (!ok) return;
    await Ajustes.restablecer();
    if (!mounted) return;
    _aviso('Ajustes restablecidos.');
  }

  Widget _titulo(String texto) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 4),
        child: Semantics(
            header: true,
            child: Text(texto, style: Theme.of(context).textTheme.titleMedium)),
      );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final u = _u;
    final nombre = (u?.displayName?.trim().isNotEmpty ?? false)
        ? u!.displayName!
        : 'Mi cuenta';
    final correo = u?.email ?? 'Sesión iniciada';
    final foto = u?.photoURL;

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
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Paleta.periwinkle,
                    foregroundColor: Paleta.marino,
                    backgroundImage: foto != null ? NetworkImage(foto) : null,
                    child: foto == null
                        ? const Icon(Icons.person, size: 36)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nombre, style: t.titleMedium),
                        Text(correo, style: t.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          _titulo('Cuenta'),
          Card(
            child: Column(
              children: [
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: const Icon(Icons.badge_outlined),
                  title: const Text('Cambiar nombre'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _cambiarNombre,
                ),
                if (_conClave) ...[
                  const Divider(height: 1),
                  ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: const Icon(Icons.lock_reset),
                    title: const Text('Cambiar contraseña'),
                    subtitle: const Text('Te enviamos un enlace al correo'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _cambiarClave,
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Icon(Icons.delete_outline,
                      color: Theme.of(context).colorScheme.error),
                  title: Text('Eliminar cuenta',
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.bold)),
                  onTap: _eliminarCuenta,
                ),
              ],
            ),
          ),

          _titulo('Apariencia'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Tema', style: t.titleSmall),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: modoTema,
                    builder: (context, modo, _) => SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ThemeMode>(
                        showSelectedIcon: true,
                        segments: const [
                          ButtonSegment(
                              value: ThemeMode.system,
                              icon: Icon(Icons.phone_android),
                              label: Text('Sistema')),
                          ButtonSegment(
                              value: ThemeMode.light,
                              icon: Icon(Icons.light_mode),
                              label: Text('Claro')),
                          ButtonSegment(
                              value: ThemeMode.dark,
                              icon: Icon(Icons.dark_mode),
                              label: Text('Oscuro')),
                        ],
                        selected: {modo},
                        onSelectionChanged: (s) => Ajustes.guardarTema(s.first),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Tamaño de letra', style: t.titleSmall),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<double>(
                    valueListenable: escalaTexto,
                    builder: (context, escala, _) => SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<double>(
                        showSelectedIcon: true,
                        segments: const [
                          ButtonSegment(value: 1.0, label: Text('Normal')),
                          ButtonSegment(value: 1.15, label: Text('Grande')),
                          ButtonSegment(
                              value: 1.3, label: Text('Muy grande')),
                        ],
                        selected: {escala},
                        onSelectionChanged: (s) =>
                            Ajustes.guardarEscala(s.first),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                      'Se suma al tamaño de letra de tu celular. Tus ajustes se guardan en este dispositivo.',
                      style: t.bodySmall),
                ],
              ),
            ),
          ),

          _titulo('Accesibilidad'),
          Card(
            child: Column(
              children: [
                ValueListenableBuilder<bool>(
                  valueListenable: textoNegrita,
                  builder: (context, v, _) => SwitchListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    secondary: const Icon(Icons.format_bold),
                    title: const Text('Texto en negrita'),
                    subtitle: const Text('Letras más gruesas, más fáciles de leer'),
                    value: v,
                    onChanged: Ajustes.guardarNegrita,
                  ),
                ),
                const Divider(height: 1),
                ValueListenableBuilder<bool>(
                  valueListenable: reducirAnimaciones,
                  builder: (context, v, _) => SwitchListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    secondary: const Icon(Icons.motion_photos_off_outlined),
                    title: const Text('Reducir animaciones'),
                    subtitle: const Text('Menos movimiento en las transiciones'),
                    value: v,
                    onChanged: Ajustes.guardarAnimaciones,
                  ),
                ),
                const Divider(height: 1),
                ValueListenableBuilder<bool>(
                  valueListenable: vibracion,
                  builder: (context, v, _) => SwitchListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    secondary: const Icon(Icons.vibration),
                    title: const Text('Vibración al reportar'),
                    subtitle: const Text('Una vibración suave al enviar un reporte'),
                    value: v,
                    onChanged: (nuevo) {
                      Ajustes.guardarVibracion(nuevo);
                      if (nuevo) Ajustes.vibrar();
                    },
                  ),
                ),
              ],
            ),
          ),

          _titulo('Ayuda'),
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              leading: const Icon(Icons.help_outline),
              title: const Text('¿Cómo funciona?'),
              subtitle: const Text('Preguntas frecuentes y privacidad'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AyudaScreen())),
            ),
          ),

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _restablecer,
            icon: const Icon(Icons.restart_alt),
            label: const Text('Restablecer ajustes'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _cerrarSesion,
            icon: const Icon(Icons.logout),
            label: const Text('Cerrar sesión'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}