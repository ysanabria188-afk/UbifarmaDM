import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../ui/theme/app_theme.dart';

class PuertaLegal extends StatefulWidget {
  final Widget child;
  const PuertaLegal({super.key, required this.child});

  @override
  State<PuertaLegal> createState() => _PuertaLegalState();
}

class _PuertaLegalState extends State<PuertaLegal> {
  static const _claveAceptado = 'aviso_legal_aceptado_v1';
  bool? _aceptado;

  @override
  void initState() {
    super.initState();
    _verificarEstado();
  }

  Future<void> _verificarEstado() async {
    final prefs = await SharedPreferences.getInstance();
    final yaAcepto = prefs.getBool(_claveAceptado) ?? false;

    if (!mounted) return;
    setState(() => _aceptado = yaAcepto);

    if (!yaAcepto) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _mostrarModalLegal());
    }
  }

  Future<void> _aceptarAviso() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_claveAceptado, true);
    if (mounted) {
      Navigator.of(context).pop();
      setState(() => _aceptado = true);
    }
  }

  void _mostrarModalLegal() {
    final tema = Theme.of(context);
    final t = tema.textTheme;
    final oscuro = tema.brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Paleta.marino.withValues(alpha: 0.75),
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          // Hereda automáticamente fondo, borde 1.5px y radio 16 de dialogTheme
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Emblema idéntico al de BienvenidaScreen (Lima + borde Marino)
                  ExcludeSemantics(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: Paleta.lima,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: oscuro ? Paleta.carbonFondo : Paleta.marino,
                          width: 2.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.gavel_rounded,
                        size: 32,
                        color: Paleta.marino,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Semantics(
                    header: true,
                    child: Text(
                      'Aviso Legal',
                      style: t.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Caja destacada con el mensaje principal de no afiliación
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: oscuro
                          ? Paleta.carbonFondo
                          : Paleta.crema,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: oscuro ? Paleta.carbonLinea : Paleta.marino,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      'UbiFarma es una plataforma ciudadana independiente. No estamos afiliados, asociados ni respaldados oficialmente por ninguna farmacia, droguería, EPS o entidad de salud.',
                      style: t.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _PuntoLegal(
                    texto:
                        'Los nombres comerciales, logotipos y sedes mostrados pertenecen a sus respectivos propietarios y se usan solo para orientación geográfica.',
                  ),
                  const _PuntoLegal(
                    texto:
                        'La información sobre filas, demoras o disponibilidad de medicamentos proviene de reportes comunitarios y puede cambiar sin previo aviso.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              // Hereda automáticamente estilo Marino/Crema (claro) o Lima/Carbón (oscuro) y altura 56px
              child: FilledButton(
                onPressed: _aceptarAviso,
                child: const Text('Entendido y continuar'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_aceptado == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_aceptado == false) {
      // Usa automáticamente scaffoldBackgroundColor (Crema en claro / Carbón en oscuro)
      return const Scaffold(body: SizedBox.shrink());
    }
    return widget.child;
  }
}

class _PuntoLegal extends StatelessWidget {
  final String texto;
  const _PuntoLegal({required this.texto});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final oscuro = tema.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(
            child: Container(
              margin: const EdgeInsets.only(top: 5),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Paleta.lima,
                shape: BoxShape.circle,
                border: Border.all(
                  color: oscuro ? Paleta.carbonLinea : Paleta.marino,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              texto,
              style: tema.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}