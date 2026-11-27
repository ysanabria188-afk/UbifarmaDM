import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/local/ajustes.dart';
import 'data/services/auth_service.dart';
import 'firebase_options.dart';
import 'screens/aviso_legal_screen.dart';
import 'ui/auth/bienvenida_screen.dart';
import 'ui/sedes/home_screen.dart';
import 'ui/splash/splash_screen.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Ajustes.cargar();
  runApp(const UbiFarmaApp());
}

class UbiFarmaApp extends StatelessWidget {
  const UbiFarmaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modoTema,
      builder: (context, modo, child) => MaterialApp(
        title: 'UbiFarma',
        debugShowCheckedModeBanner: false,
        theme: construirTema(Brightness.light),
        darkTheme: construirTema(Brightness.dark),
        themeMode: modo,
        builder: (context, app) {
          return ListenableBuilder(
            listenable: Listenable.merge([
              escalaTexto,
              textoNegrita,
              reducirAnimaciones,
            ]),
            builder: (context, _) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: TextScaler.linear(
                    mq.textScaler.scale(1) * escalaTexto.value,
                  ),
                  boldText: mq.boldText || textoNegrita.value,
                  disableAnimations:
                      mq.disableAnimations || reducirAnimaciones.value,
                ),
                child: app!,
              );
            },
          );
        },
        home: const SplashScreen(
          destino: PuertaLegal(
            child: _PuertaSesion(),
          ),
        ),
      ),
    );
  }
}

/// Bienvenida si no hay sesión; Home si ya la hay.
class _PuertaSesion extends StatelessWidget {
  const _PuertaSesion();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService.cambiosSesion,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snap.hasData ? const HomeScreen() : const BienvenidaScreen();
      },
    );
  }
}