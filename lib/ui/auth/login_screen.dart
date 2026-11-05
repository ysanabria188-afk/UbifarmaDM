import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../data/services/auth_service.dart';
import '../theme/app_theme.dart';
import '../sedes/home_screen.dart';

final RegExp _formatoCorreo = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)*\.[A-Za-z]{2,}$');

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
        return 'La contraseña es muy débil. Usa mínimo 8 caracteres.';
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
        (_) => false);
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
            email: correo, password: _clave.text);
        await cred.user?.updateDisplayName(_nombre.text.trim());
      } else {
        await auth.signInWithEmailAndPassword(
            email: correo, password: _clave.text);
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
        _errorGeneral = 'Ocurrió un error inesperado. Inténtalo de nuevo.';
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
        // Si la persona cerró la ventana, no mostramos error.
        _errorGeneral =
            cancelados.contains(e.code) ? null : _mensaje(e);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargandoGoogle = false;
        _errorGeneral = 'No pudimos iniciar con Google. Inténtalo de nuevo.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_registro ? 'Crear cuenta' : 'Iniciar sesión')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                autovalidateMode: _auto,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                        _registro
                            ? 'Crea tu cuenta para reportar y ayudar a otros.'
                            : 'Qué bueno verte de nuevo.',
                        style: t.titleMedium),
                    const SizedBox(height: 20),
                    if (_registro) ...[
                      TextFormField(
                        controller: _nombre,
                        textInputAction: TextInputAction.next,
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.name],
                        decoration: decoracionCampo(context,
                            etiqueta: 'Nombre', icono: Icons.person_outline),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Escribe tu nombre'
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      controller: _correo,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: decoracionCampo(context,
                          etiqueta: 'Correo electrónico',
                          ayuda: 'nombre@correo.com',
                          icono: Icons.mail_outline),
                      validator: (v) {
                        final texto = v?.trim() ?? '';
                        if (texto.isEmpty) return 'Escribe tu correo';
                        if (!_formatoCorreo.hasMatch(texto)) {
                          return 'Escribe un correo válido, por ejemplo: nombre@correo.com';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _clave,
                      obscureText: !_verClave,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _enviar(),
                      decoration: decoracionCampo(
                        context,
                        etiqueta: 'Contraseña',
                        icono: Icons.lock_outline,
                        apoyo: _registro ? 'Mínimo 8 caracteres' : null,
                        sufijo: IconButton(
                          tooltip: _verClave
                              ? 'Ocultar contraseña'
                              : 'Mostrar contraseña',
                          icon: Icon(_verClave
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () =>
                              setState(() => _verClave = !_verClave),
                        ),
                      ),
                      validator: (v) {
                        final clave = v ?? '';
                        if (clave.isEmpty) return 'Escribe tu contraseña';
                        if (_registro && clave.length < 8) {
                          return 'Usa mínimo 8 caracteres';
                        }
                        return null;
                      },
                    ),
                    if (_errorGeneral != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Semantics(
                          liveRegion: true,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.error, color: c.error),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(_errorGeneral!,
                                    style: t.bodyMedium?.copyWith(
                                        color: c.error,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _ocupado ? null : _enviar,
                      child: _cargando
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 3, color: c.onPrimary),
                                ),
                                const SizedBox(width: 12),
                                Text(_registro
                                    ? 'Creando cuenta...'
                                    : 'Entrando...'),
                              ],
                            )
                          : Text(_registro ? 'Crear cuenta' : 'Iniciar sesión'),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('o', style: t.bodyLarge),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 20),
                    OutlinedButton.icon(
                      onPressed: _ocupado ? null : _conGoogle,
                      icon: _cargandoGoogle
                          ? SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                  strokeWidth: 3, color: c.onSurface),
                            )
                          : const Icon(Icons.account_circle_outlined),
                      label: Text(_cargandoGoogle
                          ? 'Conectando con Google...'
                          : 'Continuar con Google'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _ocupado
                          ? null
                          : () => setState(() {
                                _registro = !_registro;
                                _errorGeneral = null;
                                _auto = AutovalidateMode.disabled;
                              }),
                      child: Text(_registro
                          ? '¿Ya tienes cuenta? Inicia sesión'
                          : '¿No tienes cuenta? Crea una'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}