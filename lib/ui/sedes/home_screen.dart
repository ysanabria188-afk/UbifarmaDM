// Pantalla principal de navegacion
// Permite acceder a las secciones de sedes, testimonios y perfil mediante una barra de navegación inferior
// Mantiene las pantallas en memoria al cambiar de seccion

import 'package:flutter/material.dart';

import '../settings/perfil_screen.dart';
import '../testimonios/testimonios_screen.dart';
import 'empresas_screen.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indice = 0;

  static const _destinos = [
    (
      icono: Icons.local_pharmacy_outlined,
      seleccionado: Icons.local_pharmacy,
      etiqueta: 'Sedes',
    ),
    (
      icono: Icons.forum_outlined,
      seleccionado: Icons.forum,
      etiqueta: 'Testimonios',
    ),
    (
      icono: Icons.person_outline_rounded,
      seleccionado: Icons.person_rounded,
      etiqueta: 'Perfil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    final fondo = oscuro ? Paleta.carbonFondo : Paleta.crema;
    final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;

    return Scaffold(
      backgroundColor: fondo,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _indice,
          children: const [
            EmpresasScreen(),
            TestimoniosScreen(),
            PerfilScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: oscuro ? Paleta.carbonTarjeta : Colors.white,
          indicatorColor: Paleta.lima.withValues(alpha: 0.22),
          elevation: 0,
          height: 76,
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            final seleccionado = states.contains(WidgetState.selected);

            return TextStyle(
              color: seleccionado ? Paleta.lima : texto,
              fontSize: 12,
              fontWeight:
                  seleccionado ? FontWeight.w800 : FontWeight.w500,
            );
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            final seleccionado = states.contains(WidgetState.selected);

            return IconThemeData(
              color: seleccionado ? Paleta.lima : texto.withValues(alpha: 0.75),
              size: seleccionado ? 25 : 23,
            );
          }),
        ),
        child: NavigationBar(
          selectedIndex: _indice,
          onDestinationSelected: (i) {
            setState(() => _indice = i);
          },
          destinations: [
            for (final destino in _destinos)
              NavigationDestination(
                icon: Icon(destino.icono),
                selectedIcon: Icon(destino.seleccionado),
                label: destino.etiqueta,
              ),
          ],
        ),
      ),
    );
  }
}
