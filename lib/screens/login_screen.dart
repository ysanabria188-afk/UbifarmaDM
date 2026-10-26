import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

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
  AutovalidateMode _auto = AutovalidateMode.disabled;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_cargando) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() => _auto = AutovalidateMode.onUserInteraction);
      return;
    }
    setState(() => _cargando = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false);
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
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _enviar,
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
                                const Text('Entrando...'),
                              ],
                            )
                          : Text(_registro ? 'Crear cuenta' : 'Iniciar sesión'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() {
                        _registro = !_registro;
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