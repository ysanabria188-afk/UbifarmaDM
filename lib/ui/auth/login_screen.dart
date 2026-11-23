// Pantalla de inicio de sesion y registro de usuarios
// Permite acceder mediante correo y contraseña o con una cuenta de Google, ademas de crear nuevas cuentas y validar los datos ingresados.

import 'dart:math' as math;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/services/auth_service.dart';
import '../theme/app_theme.dart';
import '../sedes/home_screen.dart';

final RegExp _formatoCorreo = RegExp(
  r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$',
);

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();

  bool _verClave = false;
  bool _registro = false;
  bool _cargando = false;
  bool _cargandoGoogle = false;

  String? _errorGeneral;
  AutovalidateMode _auto = AutovalidateMode.disabled;

  bool get _ocupado => _cargando || _cargandoGoogle;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  String _mensaje(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'Correo o contraseña incorrectos. Si no tienes cuenta, créala primero.';
      case 'invalid-email':
        return 'El correo no tiene un formato válido.';
      case 'email-already-in-use':
        return 'Ese correo ya está registrado. Inicia sesión.';
      case 'weak-password':
        return 'La contraseña es muy débil. Usa mí­nimo 8 caracteres.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Revisa tu red e inténtalo de nuevo.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera unos minutos.';
      case 'user-disabled':
        return 'Esta cuenta fue deshabilitada.';
      case 'account-exists-with-different-credential':
        return 'Ese correo ya existe con otro método de acceso. Usa correo y contraseña.';
      default:
        return 'No pudimos completar la acción (${e.code}).';
    }
  }

  void _irAlHome() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
      (_) => false,
    );
  }

  Future<void> _enviar() async {
    if (_ocupado) return;

    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _auto = AutovalidateMode.onUserInteraction);
      return;
    }

    setState(() {
      _cargando = true;
      _errorGeneral = null;
    });

    final auth = FirebaseAuth.instance;
    final correo = _correo.text.trim();

    try {
      if (_registro) {
        final cred = await auth.createUserWithEmailAndPassword(
          email: correo,
          password: _clave.text,
        );
        await cred.user?.updateDisplayName(_nombre.text.trim());
      } else {
        await auth.signInWithEmailAndPassword(
          email: correo,
          password: _clave.text,
        );
      }

      if (!mounted) return;
      _irAlHome();
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorGeneral = _mensaje(e);
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorGeneral =
            'Ocurrió un error inesperado. Inténtalo de nuevo.';
        _cargando = false;
      });
    }
  }

  Future<void> _conGoogle() async {
    if (_ocupado) return;

    setState(() {
      _cargandoGoogle = true;
      _errorGeneral = null;
    });

    try {
      final user = await AuthService.iniciarConGoogle();

      if (!mounted) return;

      if (user != null) {
        _irAlHome();
      } else {
        setState(() => _cargandoGoogle = false);
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      const cancelados = {
        'canceled',
        'cancelled',
        'web-context-canceled',
        'popup-closed-by-user',
        'cancelled-popup-request',
      };

      setState(() {
        _cargandoGoogle = false;
        _errorGeneral = cancelados.contains(e.code) ? null : _mensaje(e);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargandoGoogle = false;
        _errorGeneral = 'No pudimos iniciar con Google. Inténtalo de nuevo.';
      });
    }
  }

  InputDecoration _decoracionCampo({
    required String ayuda,
    required IconData icono,
    Widget? sufijo,
    required bool oscuro,
  }) {
    return InputDecoration(
      hintText: ayuda,
      hintStyle: GoogleFonts.atkinsonHyperlegible(
        color: oscuro
            ? Paleta.carbonTextoSecundario.withValues(alpha: 0.75)
            : Paleta.marino.withValues(alpha: 0.55),
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icono,
        color: oscuro ? Paleta.lima : Paleta.marino,
        size: 21,
      ),
      suffixIcon: sufijo,
      filled: true,
      fillColor: oscuro
          ? const Color(0xFF263409)
          : Paleta.lima.withValues(alpha: 0.16),
      contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 19),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: oscuro
              ? Paleta.lima.withValues(alpha: 0.16)
              : Paleta.marino.withValues(alpha: 0.12),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Paleta.lima, width: 1.7),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _etiqueta(String texto, bool oscuro) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: GoogleFonts.atkinsonHyperlegible(
          color: oscuro ? Paleta.carbonTexto : Paleta.marino,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _campo({
    required String etiqueta,
    required String ayuda,
    required IconData icono,
    required bool oscuro,
    required TextEditingController controller,
    TextInputType? teclado,
    TextInputAction? accion,
    Iterable<String>? autofill,
    String? Function(String?)? validar,
    bool ocultar = false,
    Widget? sufijo,
    void Function(String)? alEnviar,
    TextCapitalization capitalizacion = TextCapitalization.none,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _etiqueta(etiqueta, oscuro),
        TextFormField(
          controller: controller,
          keyboardType: teclado,
          textInputAction: accion,
          autofillHints: autofill,
          obscureText: ocultar,
          textCapitalization: capitalizacion,
          onFieldSubmitted: alEnviar,
          style: GoogleFonts.atkinsonHyperlegible(
            color: oscuro ? Paleta.carbonTexto : Paleta.marino,
            fontSize: 16,
          ),
          decoration: _decoracionCampo(
            ayuda: ayuda,
            icono: icono,
            sufijo: sufijo,
            oscuro: oscuro,
          ),
          validator: validar,
        ),
      ],
    );
  }

  Widget _botonPrincipal(bool oscuro) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFB3EB07), Color(0xFF8DBF05), Color(0xFF263409)],
          ),
          borderRadius: BorderRadius.circular(15),
        ),
        child: ElevatedButton(
          onPressed: _ocupado ? null : _enviar,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Paleta.marino,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
          child: _cargando
              ? const SizedBox(
                  width: 23,
                  height: 23,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Paleta.marino,
                  ),
                )
              : Text(
                  _registro ? 'Crear mi cuenta' : 'Iniciar sesión',
                  style: GoogleFonts.oswald(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        ),
      ),
    );
  }

  Widget _botonGoogle(bool oscuro) {
    return SizedBox(
      height: 55,
      child: OutlinedButton(
        onPressed: _ocupado ? null : _conGoogle,
        style: OutlinedButton.styleFrom(
          foregroundColor: oscuro ? Paleta.carbonTexto : Paleta.marino,
          side: BorderSide(
            color: oscuro
                ? Paleta.lima.withValues(alpha: 0.65)
                : Paleta.marino.withValues(alpha: 0.35),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: _cargandoGoogle
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.3,
                  color: Paleta.lima,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'G',
                    style: GoogleFonts.atkinsonHyperlegible(
                      color: const Color(0xFF4285F4),
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Continuar con Google',
                    style: GoogleFonts.atkinsonHyperlegible(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _separadorO() {
    final linea = Expanded(
      child: Divider(color: Paleta.lima.withValues(alpha: 0.8), thickness: 1.2),
    );

    return Row(
      children: [
        linea,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'o',
            style: GoogleFonts.oswald(
              color: Paleta.lima,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        linea,
      ],
    );
  }

  Widget _mensajeError() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.red.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _errorGeneral!,
              style: GoogleFonts.atkinsonHyperlegible(
                color: Colors.redAccent,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _formulario({
    required bool oscuro,
    required bool escritorio,
    required Color texto,
    required Color secundario,
  }) {
    return Form(
      key: _formKey,
      autovalidateMode: _auto,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Image.asset(
              'assets/images/logo_ubifarma.png',
              width: escritorio ? 150 : 130,
              height: escritorio ? 150 : 130,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 3),
          Center(
            child: RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: 'Ubi',
                    style: GoogleFonts.oswald(
                      color: Paleta.lima,
                      fontSize: 43,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: 'farma',
                    style: GoogleFonts.oswald(
                      color: texto,
                      fontSize: 43,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 27),
          Text(
            _registro ? 'Crear cuenta' : 'Inicia sesión',
            style: GoogleFonts.oswald(
              color: texto,
              fontSize: 31,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _registro ? 'Completa tus datos para comenzar.' : 'Para continuar.',
            style: GoogleFonts.atkinsonHyperlegible(
              color: secundario,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 25),
          if (_registro) ...[
            _campo(
              etiqueta: 'Nombre completo',
              ayuda: 'Ingresa tu nombre',
              icono: Icons.person_outline_rounded,
              oscuro: oscuro,
              controller: _nombre,
              accion: TextInputAction.next,
              autofill: const [AutofillHints.name],
              capitalizacion: TextCapitalization.words,
              validar: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Escribe tu nombre' : null,
            ),
            const SizedBox(height: 18),
          ],
          _campo(
            etiqueta: 'Correo electrónico',
            ayuda: 'Ejemplo@correo.com',
            icono: Icons.mail_outline_rounded,
            oscuro: oscuro,
            controller: _correo,
            teclado: TextInputType.emailAddress,
            accion: TextInputAction.next,
            autofill: const [AutofillHints.email],
            validar: (v) {
              final valor = v?.trim() ?? '';
              if (valor.isEmpty) return 'Escribe tu correo';
              if (!_formatoCorreo.hasMatch(valor)) {
                return 'Escribe un correo vÃƒÂ¡lido';
              }
              return null;
            },
          ),
          const SizedBox(height: 18),
          _campo(
            etiqueta: 'Contraseña',
            ayuda: _registro
                ? 'Mí­nimo 8 caracteres'
                : 'Escribe tu contraseña',
            icono: Icons.lock_outline_rounded,
            oscuro: oscuro,
            controller: _clave,
            accion: TextInputAction.done,
            ocultar: !_verClave,
            alEnviar: (_) => _enviar(),
            sufijo: IconButton(
              tooltip: _verClave
                  ? 'Ocultar contraseña'
                  : 'Mostrar contraseña',
              icon: Icon(
                _verClave
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: oscuro ? Paleta.carbonTextoSecundario : Paleta.marino,
              ),
              onPressed: () => setState(() => _verClave = !_verClave),
            ),
            validar: (v) {
              final clave = v ?? '';
              if (clave.isEmpty) return 'Escribe tu contraseña';
              if (_registro && clave.length < 8) {
                return 'Usa mí­nimo 8 caracteres';
              }
              return null;
            },
          ),
          if (_errorGeneral != null) ...[
            const SizedBox(height: 17),
            _mensajeError(),
          ],
          const SizedBox(height: 24),
          if (_registro) _botonPrincipal(oscuro),
          if (!_registro) ...[
            _separadorO(),
            const SizedBox(height: 20),
            _botonGoogle(oscuro),
            const SizedBox(height: 15),
            _botonPrincipal(oscuro),
          ],
          const SizedBox(height: 18),
          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _registro
                      ? '¿Ya tienes una cuenta? '
                      : '¿No tienes una cuenta? ',
                  style: GoogleFonts.atkinsonHyperlegible(
                    color: secundario,
                    fontSize: 14,
                  ),
                ),
                TextButton(
                  onPressed: _ocupado
                      ? null
                      : () {
                          setState(() {
                            _registro = !_registro;
                            _errorGeneral = null;
                            _auto = AutovalidateMode.disabled;
                          });
                        },
                  style: TextButton.styleFrom(
                    foregroundColor: Paleta.lima,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    _registro ? 'Inicia sesión' : 'Crear cuenta',
                    style: GoogleFonts.atkinsonHyperlegible(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final colorEscamas = oscuro ? Paleta.escamasOscuro : Paleta.escamasClaro;
    final ancho = MediaQuery.of(context).size.width;
    final escritorio = ancho >= 900;

    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;
    final secundario = oscuro
        ? Paleta.carbonTextoSecundario
        : Paleta.textoSecundario;

    return Scaffold(
      backgroundColor: oscuro ? Paleta.carbonFondo : Paleta.crema,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final anchoContenido = math.min(
              constraints.maxWidth - 48,
              escritorio ? 480.0 : 440.0,
            );
            final altoEscamas = escritorio ? 390.0 : 300.0;

            return Stack(
              children: [
                // Escamas en la parte superior de la pantalla (sin tarjeta),
                // igual que en Bienvenida.
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: altoEscamas,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _EscamasPainter(
                        color: colorEscamas,
                        opacidad: 0.20,
                        tamanoPunto: escritorio ? 1.0 : 1.55,
                      ),
                      size: Size(constraints.maxWidth, altoEscamas),
                    ),
                  ),
                ),
                SizedBox.expand(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 24,
                      ),
                      child: SizedBox(
                        width: anchoContenido,
                        child: _formulario(
                          oscuro: oscuro,
                          escritorio: escritorio,
                          texto: texto,
                          secundario: secundario,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Trama de escamas: misma que en Bienvenida (retÃƒÂ­cula rotada, grandes y
/// fundidas arriba, cuadritos pequeÃƒÂ±os hacia abajo).
class _EscamasPainter extends CustomPainter {
  final Color color;
  final double opacidad;
  final double tamanoPunto;

  const _EscamasPainter({
    required this.color,
    this.opacidad = 1.0,
    this.tamanoPunto = 1.0,
  });

  double _random(int seed) {
    final value = math.sin(seed * 127.1 + 311.7) * 43758.5453;
    return value - value.floorToDouble();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width * 0.45, size.height * -0.02);
    final radioX = size.width * 0.85;
    final radioY = size.height * 1.0;

    final escala = math.min(size.width, size.height) / 560 * tamanoPunto;

    final paso = 23 * escala;
    const giroReticula = -0.21;
    final cosG = math.cos(giroReticula);
    final sinG = math.sin(giroReticula);

    final n = (math.max(radioX, radioY) * 1.3 / paso).ceil();
    final camino = Path();

    for (int j = -n; j <= n; j++) {
      for (int i = -n; i <= n; i++) {
        final seed = (j + n) * 1000 + (i + n);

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

        final desorden = paso * (0.30 + 0.15 * (1 - t0.clamp(0.0, 1.0)));
        px += (_random(seed + 5) - 0.5) * desorden;
        py += (_random(seed + 9) - 0.5) * desorden;

        final dx = px / radioX;
        final dy = py / radioY;
        final ondulacion =
            0.08 * math.sin(dx * 5.1 + 1.3) * math.sin(dy * 4.3 + 0.4);
        final t = math.sqrt(dx * dx + dy * dy) + ondulacion;

        if (t >= 1) continue;

        var rad = 10.5 * escala * (1 - math.pow(t, 1.9));
        rad *= 0.75 + _random(seed + 21) * 0.5;
        if (rad < 1.0 * escala) continue;

        final centroPunto = Offset(centro.dx + px, centro.dy + py);

        if (centroPunto.dx < -20 ||
            centroPunto.dx > size.width + 20 ||
            centroPunto.dy < -20 ||
            centroPunto.dy > size.height + 20) {
          continue;
        }

        final lados = rad < 4.8 * escala ? 4 : 7;
        final giro = lados == 4
            ? 0.3 + _random(seed + 33) * 0.5
            : _random(seed + 33) * 0.8;

        for (int lado = 0; lado < lados; lado++) {
          final angulo = giro + lado * math.pi * 2 / lados;
          final irregularidad = lados == 4
              ? 1.0
              : 0.74 + _random(seed * 53 + lado) * 0.40;
          final punto = Offset(
            centroPunto.dx + math.cos(angulo) * rad * irregularidad,
            centroPunto.dy + math.sin(angulo) * rad * irregularidad,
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
    return oldDelegate.color != color ||
        oldDelegate.opacidad != opacidad ||
        oldDelegate.tamanoPunto != tamanoPunto;
  }
}
