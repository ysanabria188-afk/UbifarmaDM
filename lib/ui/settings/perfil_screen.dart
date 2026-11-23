// Pantalla de perfil y configuración de la cuenta
// Permite actualizar los datos personales, gestionar la cuenta, cambiar la apariencia y configurar opciones de accesibilidad
// Incluye acceso a la ayuda, restablecimiento de ajustes y cierre de sesion

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../data/local/ajustes.dart';
import '../../data/services/auth_service.dart';
import '../theme/app_theme.dart';
import 'ayuda_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  void _aviso(String mensaje) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<bool> _confirmar(
    String titulo,
    String texto,
    String boton,
  ) async {
    final r = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(boton),
          ),
        ],
      ),
    );

    return r == true;
  }

  Future<void> _cambiarNombre() async {
    final ctl = TextEditingController(text: AuthService.nombre ?? '');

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
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, ctl.text.trim()),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    ctl.dispose();

    if (nuevo == null || nuevo.isEmpty) return;

    final error = await AuthService.cambiarNombre(nuevo);

    if (!mounted) return;

    if (error == null) {
      setState(() {});
      _aviso('Nombre actualizado.');
    } else {
      _aviso('No se pudo cambiar el nombre ($error).');
    }
  }

  Future<void> _cambiarClave() async {
    final correo = AuthService.correo;
    if (correo == null) return;

    final ok = await _confirmar(
      'Cambiar contraseña',
      'Te enviaremos un enlace a $correo para crear una contraseña nueva.',
      'Enviar enlace',
    );

    if (!ok) return;

    final error = await AuthService.enviarEnlaceClave();

    if (!mounted) return;

    _aviso(
      error == null
          ? 'Enlace enviado. Revisa tu correo.'
          : error == 'network-request-failed'
              ? 'Sin conexión. Inténtalo de nuevo.'
              : 'No se pudo enviar el enlace ($error).',
    );
  }

  Future<void> _eliminarCuenta() async {
    final ok = await _confirmar(
      '¿Eliminar tu cuenta?',
      'Esta acción no se puede deshacer. Perderás el acceso con este correo.',
      'Eliminar',
    );

    if (!ok) return;

    final error = await AuthService.eliminarCuenta();

    // Si salió bien, main.dart vuelve automáticamente a Bienvenida.
    if (!mounted || error == null) return;

    _aviso(
      error == 'requires-recent-login'
          ? 'Por seguridad, cierra sesión, vuelve a entrar y repite este paso.'
          : 'No se pudo eliminar la cuenta ($error).',
    );
  }

  Future<void> _cerrarSesion() async {
    final ok = await _confirmar(
      '¿Cerrar sesión?',
      'Tendrás que volver a iniciar sesión para reportar.',
      'Cerrar sesión',
    );

    if (ok) await AuthService.cerrarSesion();
  }

  Future<void> _restablecer() async {
    final ok = await _confirmar(
      'Restablecer ajustes',
      'El tema, el tamaño de letra y la accesibilidad volverán a sus valores originales.',
      'Restablecer',
    );

    if (!ok) return;

    await Ajustes.restablecer();

    if (!mounted) return;

    _aviso('Ajustes restablecidos.');
  }

  Widget _titulo(String texto, IconData icono) {
    final t = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 27, bottom: 14),
      child: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: Paleta.lima.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icono, color: Paleta.lima, size: 21),
          ),
          const SizedBox(width: 12),
          Text(
            texto,
            style: t.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjeta({
    required Widget child,
    EdgeInsetsGeometry padding = EdgeInsets.zero,
  }) {
    final theme = Theme.of(context);
    final oscuro = theme.brightness == Brightness.dark;
    final c = theme.colorScheme;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: oscuro ? Paleta.carbonTarjeta : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: oscuro
              ? Paleta.carbonLinea
              : c.outlineVariant.withValues(alpha: 0.65),
        ),
      ),
      child: child,
    );
  }

  Widget _encabezadoUsuario(
    BuildContext context,
    String nombre,
    String correo,
    String? foto,
  ) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Paleta.lima.withValues(alpha: oscuro ? 0.16 : 0.20),
            Paleta.lima.withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: Paleta.lima.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Paleta.lima,
                width: 2,
              ),
            ),
            child: CircleAvatar(
              radius: 35,
              backgroundColor: Paleta.periwinkle,
              foregroundColor: Paleta.marino,
              backgroundImage: foto != null ? NetworkImage(foto) : null,
              child: foto == null
                  ? const Icon(Icons.person_outline, size: 39)
                  : null,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nombre,
                  style: t.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: c.onSurface,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  correo,
                  style: t.bodyMedium?.copyWith(
                    color: c.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 11),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Paleta.lima.withValues(alpha: 0.17),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    'Mi cuenta Ubifarma',
                    style: t.labelSmall?.copyWith(
                      color: oscuro ? Paleta.lima : Paleta.marino,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _opcion({
    required IconData icono,
    required String titulo,
    String? descripcion,
    VoidCallback? onTap,
    Color? color,
  }) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final tono = color ?? Paleta.lima;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 7,
      ),
      leading: Container(
        width: 43,
        height: 43,
        decoration: BoxDecoration(
          color: tono.withValues(alpha: 0.13),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icono, color: tono, size: 22),
      ),
      title: Text(
        titulo,
        style: t.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: color ?? c.onSurface,
        ),
      ),
      subtitle: descripcion == null
          ? null
          : Text(
              descripcion,
              style: t.bodySmall?.copyWith(
                color: c.onSurfaceVariant,
                height: 1.4,
              ),
            ),
      trailing: onTap == null
          ? null
          : Icon(
              Icons.chevron_right_rounded,
              color: c.onSurfaceVariant,
            ),
      onTap: onTap,
    );
  }

  Widget _separador() {
    return Divider(
      height: 1,
      indent: 76,
      endIndent: 17,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }

  Widget _apariencia(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;

    return _tarjeta(
      padding: const EdgeInsets.all(19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tema de la aplicación',
            style: t.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 13),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: modoTema,
            builder: (context, modo, _) {
              return SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: true,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.phone_android),
                      label: Text('Sistema'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode),
                      label: Text('Claro'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode),
                      label: Text('Oscuro'),
                    ),
                  ],
                  selected: {modo},
                  onSelectionChanged: (s) {
                    Ajustes.guardarTema(s.first);
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Tamaño de letra',
            style: t.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 13),
          ValueListenableBuilder<double>(
            valueListenable: escalaTexto,
            builder: (context, escala, _) {
              return SizedBox(
                width: double.infinity,
                child: SegmentedButton<double>(
                  showSelectedIcon: true,
                  segments: const [
                    ButtonSegment(value: 1.0, label: Text('Normal')),
                    ButtonSegment(value: 1.15, label: Text('Grande')),
                    ButtonSegment(value: 1.3, label: Text('Muy grande')),
                  ],
                  selected: {escala},
                  onSelectionChanged: (s) {
                    Ajustes.guardarEscala(s.first);
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 13),
          Text(
            'Se suma al tamaño de letra de tu celular. Tus ajustes se guardan en este dispositivo.',
            style: t.bodySmall?.copyWith(
              color: c.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _accesibilidad() {
    return _tarjeta(
      child: Column(
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: textoNegrita,
            builder: (context, v, _) {
              return SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 6,
                ),
                secondary: const Icon(Icons.format_bold),
                title: const Text('Texto en negrita'),
                subtitle: const Text(
                  'Letras más gruesas, más fáciles de leer',
                ),
                value: v,
                onChanged: Ajustes.guardarNegrita,
              );
            },
          ),
          _separador(),
          ValueListenableBuilder<bool>(
            valueListenable: reducirAnimaciones,
            builder: (context, v, _) {
              return SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 6,
                ),
                secondary: const Icon(
                  Icons.motion_photos_off_outlined,
                ),
                title: const Text('Reducir animaciones'),
                subtitle: const Text(
                  'Menos movimiento en las transiciones',
                ),
                value: v,
                onChanged: Ajustes.guardarAnimaciones,
              );
            },
          ),
          _separador(),
          ValueListenableBuilder<bool>(
            valueListenable: vibracion,
            builder: (context, v, _) {
              return SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 6,
                ),
                secondary: const Icon(Icons.vibration),
                title: const Text('Vibración al reportar'),
                subtitle: const Text(
                  'Una vibración suave al enviar un reporte',
                ),
                value: v,
                onChanged: (nuevo) {
                  Ajustes.guardarVibracion(nuevo);
                  if (nuevo) Ajustes.vibrar();
                },
              );
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = AuthService.nombre ?? 'Mi cuenta';
    final correo = AuthService.correo ?? 'Sesión iniciada';
    final foto = AuthService.foto;
    final errorColor = Theme.of(context).colorScheme.error;
    final c = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: c.surface,
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: c.surface.withValues(alpha: 0.94),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final ancho = constraints.maxWidth;
          final escritorio = ancho >= 900;
          final panelW = ancho;
          const panelH = 390.0;

          return Stack(
            children: [
              // Escamas decorativas en toda la parte superior.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: panelH,
                child: IgnorePointer(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _EscamasPainter(
                            color: Paleta.lima,
                            opacidad: 0.20,
                            centro: Offset(
                              panelW * -0.02,
                              panelH * 0.38,
                            ),
                            radioX: panelW * 0.42,
                            radioY: panelH * 0.19,
                            escala: (panelW / 390 * 0.62)
                                .clamp(0.5, 0.9)
                                .toDouble(),
                            semilla: 0,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _EscamasPainter(
                            color: Paleta.lima,
                            opacidad: 0.20,
                            centro: Offset(
                              panelW * 1.02,
                              panelH * 0.73,
                            ),
                            radioX: panelW * 0.42,
                            radioY: panelH * 0.19,
                            escala: (panelW / 390 * 0.62)
                                .clamp(0.5, 0.9)
                                .toDouble(),
                            semilla: 7919,
                            giro: 0.21,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1050),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      escritorio ? 30 : 18,
                      24,
                      escritorio ? 30 : 18,
                      35,
                    ),
                    children: [
                      _encabezadoUsuario(
                        context,
                        nombre,
                        correo,
                        foto,
                      ),

                      _titulo(
                        'Cuenta',
                        Icons.manage_accounts_outlined,
                      ),
                      _tarjeta(
                        child: Column(
                          children: [
                            _opcion(
                              icono: Icons.badge_outlined,
                              titulo: 'Cambiar nombre',
                              descripcion:
                                  'Actualiza el nombre de tu perfil',
                              onTap: _cambiarNombre,
                            ),
                            if (AuthService.conClave) ...[
                              _separador(),
                              _opcion(
                                icono: Icons.lock_reset_rounded,
                                titulo: 'Cambiar contraseña',
                                descripcion:
                                    'Recibe un enlace en tu correo',
                                onTap: _cambiarClave,
                              ),
                            ],
                            _separador(),
                            _opcion(
                              icono: Icons.delete_outline_rounded,
                              titulo: 'Eliminar cuenta',
                              descripcion:
                                  'Eliminar permanentemente tu acceso',
                              color: errorColor,
                              onTap: _eliminarCuenta,
                            ),
                          ],
                        ),
                      ),

                      _titulo(
                        'Apariencia',
                        Icons.palette_outlined,
                      ),
                      _apariencia(context),

                      _titulo(
                        'Accesibilidad',
                        Icons.accessibility_new_rounded,
                      ),
                      _accesibilidad(),

                      _titulo(
                        'Ayuda',
                        Icons.help_outline_rounded,
                      ),
                      _tarjeta(
                        child: _opcion(
                          icono: Icons.support_agent_outlined,
                          titulo: '¿Cómo funciona?',
                          descripcion:
                              'Preguntas frecuentes y privacidad',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AyudaScreen(),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 28),

                      OutlinedButton.icon(
                        onPressed: _restablecer,
                        icon: const Icon(Icons.restart_alt_rounded),
                        label: const Text('Restablecer ajustes'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(51),
                        ),
                      ),

                      const SizedBox(height: 13),

                      OutlinedButton.icon(
                        onPressed: _cerrarSesion,
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Cerrar sesión'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: errorColor,
                          side: BorderSide(
                            color: errorColor.withValues(alpha: 0.55),
                          ),
                          minimumSize: const Size.fromHeight(51),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

//escamas

class _EscamasPainter extends CustomPainter {
  final Color color;
  final double opacidad;
  final Offset centro;
  final double radioX;
  final double radioY;
  final double escala;
  final int semilla;
  final double giro;

  const _EscamasPainter({
    required this.color,
    required this.centro,
    required this.radioX,
    required this.radioY,
    required this.escala,
    this.opacidad = 1.0,
    this.semilla = 0,
    this.giro = -0.21,
  });

  double _random(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paso = 20 * escala;
    final cosG = math.cos(giro);
    final sinG = math.sin(giro);

    final n = (math.max(radioX, radioY) * 1.3 / paso).ceil();
    final camino = ui.Path();

    for (int j = -n; j <= n; j++) {
      for (int i = -n; i <= n; i++) {
        final seed = (j + n) * 1000 + (i + n) + semilla;

        final x = i * paso;
        final y = j * paso;
        final rx = x * cosG - y * sinG;
        final ry = x * sinG + y * cosG;

        final t0 = math.sqrt(
          math.pow(rx / radioX, 2) + math.pow(ry / radioY, 2),
        );

        final factor = 0.70 + 0.30 * t0.clamp(0.0, 1.2);

        var px = rx * factor;
        var py = ry * factor;

        final desorden =
            paso * (0.30 + 0.15 * (1 - t0.clamp(0.0, 1.0)));

        px += (_random(seed + 5) - 0.5) * desorden;
        py += (_random(seed + 9) - 0.5) * desorden;

        final dx = px / radioX;
        final dy = py / radioY;

        final ondulacion =
            0.08 *
            math.sin(dx * 5.1 + 1.3) *
            math.sin(dy * 4.3 + 0.4);

        final t = math.sqrt(dx * dx + dy * dy) + ondulacion;

        if (t >= 1) continue;

        var rad = 10.5 * escala * (1 - math.pow(t, 1.9));
        rad *= 0.7 + _random(seed + 21) * 0.6;

        if (rad < 1.0 * escala) continue;

        final centroPunto = Offset(
          centro.dx + px,
          centro.dy + py,
        );

        if (centroPunto.dx < -20 ||
            centroPunto.dx > size.width + 20 ||
            centroPunto.dy < -20 ||
            centroPunto.dy > size.height + 20) {
          continue;
        }

        final lados = rad < 4.8 * escala ? 4 : 7;

        final giroPunto = lados == 4
            ? 0.3 + _random(seed + 33) * 0.5
            : _random(seed + 33) * 0.8;

        for (int lado = 0; lado < lados; lado++) {
          final angulo = giroPunto + lado * math.pi * 2 / lados;

          final irregularidad = lados == 4
              ? 1.0
              : 0.74 + _random(seed * 53 + lado) * 0.40;

          final punto = Offset(
            centroPunto.dx +
                math.cos(angulo) * rad * irregularidad,
            centroPunto.dy +
                math.sin(angulo) * rad * irregularidad,
          );

          if (lado == 0) {
            camino.moveTo(punto.dx, punto.dy);
          } else {
            camino.lineTo(punto.dx, punto.dy);
          }
        }

        camino.close();
      }
    }

    canvas.drawPath(
      camino,
      Paint()
        ..color = color.withValues(alpha: opacidad)
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _EscamasPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.opacidad != opacidad || oldDelegate.centro != centro || oldDelegate.radioX != radioX ||
        oldDelegate.radioY != radioY || oldDelegate.escala != escala || oldDelegate.semilla != semilla || oldDelegate.giro != giro;
  }
}
