// Configuracion visual global
// Centraliza la paleta de colores utilizada en toda la app, incluyendo los colores de los temas claro y oscuro
// Define la tipografía Atkinson Hyperlegible y establece los estilos generales de textos, botones, tarjetas, campos de entrada, barras de navegacion, controles y elementos interactivos

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Paleta {
  // Modo claro
  static const marino = Color(0xFF030F36);
  static const periwinkle = Color(0xFF899CFC);
  static const lima = Color(0xFFB3EB07);
  static const oliva = Color(0xFF8DBF05);
  static const crema = Color(0xFFFEFBE6);
  static const textoSecundario = Color(0xFF2B3563);
  static const rojo = Color(0xFF9B1C1C);
  static const ambar = Color(0xFFFFC247);
  static const grisCerrado = Color(0xFF6B7280);
  static const limaEstado = Color(0xFFB6F000);
  static const rojoNoDisponible = Color(0xFFE17B75);
  static const ambarDemorado = Color(0xFFFFC041);

  // Colores de las escamas
  static const escamasClaro = Color(0xFFAEB4BE);
  static const escamasOscuro = Color(0xFFB3EB07);

  // Modo oscuro
  static const carbonFondo = Color(0xFF121417);
  static const carbonTarjeta = Color(0xFF1C1F24);
  static const carbonTexto = Color(0xFFF2EFE0);
  static const carbonTextoSecundario = Color(0xFFC4C9D4);
  static const carbonLinea = Color(0xFF3B414C);
  static const errorOscuro = Color(0xFFFF9E9E);

  // Compatibilidad con otras pantallas
  static const marinoClaro = carbonTarjeta;
  static const textoSecundarioOscuro = carbonTextoSecundario;
}

ThemeData construirTema(Brightness brillo) {
  final oscuro = brillo == Brightness.dark;

  final fondo = oscuro ? Paleta.carbonFondo : Paleta.crema;
  final superficie = oscuro ? Paleta.carbonTarjeta : Colors.white;
  final texto = oscuro ? Paleta.carbonTexto : Paleta.marino;
  final secundario = oscuro
      ? Paleta.carbonTextoSecundario
      : Paleta.textoSecundario;
  final primario = oscuro ? Paleta.lima : Paleta.marino;
  final sobrePrimario = oscuro ? Paleta.carbonFondo : Paleta.crema;
  final error = oscuro ? Paleta.errorOscuro : Paleta.rojo;
  final linea = oscuro ? Paleta.carbonLinea : const Color(0xFFE5E3D6);
  final pistaSlider = oscuro ? Paleta.carbonLinea : const Color(0xFFD6D9E5);

  final esquema = ColorScheme(
    brightness: brillo,
    primary: primario,
    onPrimary: sobrePrimario,
    primaryContainer: Paleta.lima,
    onPrimaryContainer: Paleta.marino,
    secondary: Paleta.periwinkle,
    onSecondary: Paleta.marino,
    secondaryContainer: Paleta.lima,
    onSecondaryContainer: Paleta.marino,
    error: error,
    onError: oscuro ? Paleta.carbonFondo : Colors.white,
    surface: superficie,
    onSurface: texto,
    onSurfaceVariant: secundario,
    outline: secundario,
    outlineVariant: linea,
    surfaceContainerHighest: superficie,
  );

  final base = GoogleFonts.atkinsonHyperlegibleTextTheme(
    ThemeData(brightness: brillo).textTheme,
  ).apply(bodyColor: texto, displayColor: texto);

  final textos = base.copyWith(
    headlineLarge: base.headlineLarge?.copyWith(
      fontSize: 34,
      fontWeight: FontWeight.bold,
      height: 1.2,
      letterSpacing: -0.5,
    ),
    headlineMedium: base.headlineMedium?.copyWith(
      fontSize: 30,
      fontWeight: FontWeight.bold,
      height: 1.25,
      letterSpacing: -0.3,
    ),
    titleLarge: base.titleLarge?.copyWith(
      fontSize: 23,
      fontWeight: FontWeight.bold,
      height: 1.3,
    ),
    titleMedium: base.titleMedium?.copyWith(
      fontSize: 19,
      fontWeight: FontWeight.bold,
      height: 1.35,
    ),
    titleSmall: base.titleSmall?.copyWith(
      fontSize: 17,
      fontWeight: FontWeight.bold,
      height: 1.35,
    ),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 17, height: 1.5),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 15, height: 1.5),
    bodySmall: base.bodySmall?.copyWith(fontSize: 13, height: 1.45),
    labelLarge: base.labelLarge?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.bold,
      height: 1.3,
    ),
    labelMedium: base.labelMedium?.copyWith(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      height: 1.3,
    ),
  );

  final formaBoton = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  );

  final bordeTarjeta = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(20),
    side: BorderSide(color: linea, width: 1),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: fondo,
    textTheme: textos,

    appBarTheme: AppBarTheme(
      backgroundColor: fondo,
      foregroundColor: texto,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textos.titleLarge?.copyWith(color: texto),
      iconTheme: IconThemeData(color: texto, size: 24),
    ),

    cardTheme: CardThemeData(
      color: superficie,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: bordeTarjeta,
      clipBehavior: Clip.antiAlias,
    ),

    dialogTheme: DialogThemeData(
      backgroundColor: superficie,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: linea, width: 1),
      ),
    ),

    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primario,
        foregroundColor: sobrePrimario,
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: formaBoton,
        textStyle: textos.labelLarge,
        elevation: 0,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: texto,
        side: BorderSide(color: linea, width: 1.2),
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: formaBoton,
        textStyle: textos.labelLarge,
      ),
    ),

    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primario,
        minimumSize: const Size(48, 44),
        textStyle: textos.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),

    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Paleta.lima,
      foregroundColor: Paleta.marino,
      elevation: 2,
      highlightElevation: 4,
      extendedTextStyle: textos.labelLarge?.copyWith(color: Paleta.marino),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),

    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      backgroundColor: superficie,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: Paleta.lima,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (estados) => IconThemeData(
          size: 25,
          color: estados.contains(WidgetState.selected)
              ? Paleta.marino
              : secundario,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (estados) => GoogleFonts.atkinsonHyperlegible(
          fontSize: 13,
          fontWeight: estados.contains(WidgetState.selected)
              ? FontWeight.bold
              : FontWeight.normal,
          height: 1.3,
          color: texto,
        ),
      ),
    ),

    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll<double>(0),
      backgroundColor: WidgetStatePropertyAll<Color>(superficie),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      side: WidgetStatePropertyAll<BorderSide>(
        BorderSide(color: linea, width: 1),
      ),
      shape: WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle?>(textos.bodyLarge),
      hintStyle: WidgetStatePropertyAll<TextStyle?>(
        textos.bodyLarge?.copyWith(color: secundario),
      ),
      constraints: const BoxConstraints(minHeight: 54),
    ),

    sliderTheme: SliderThemeData(
      trackHeight: 6,
      activeTrackColor: primario,
      inactiveTrackColor: pistaSlider,
      thumbColor: primario,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
      valueIndicatorColor: primario,
      valueIndicatorTextStyle: textos.labelLarge?.copyWith(
        color: sobrePrimario,
      ),
    ),

    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: oscuro ? Paleta.lima : Paleta.marino,
      contentTextStyle: textos.bodyMedium?.copyWith(
        color: oscuro ? Paleta.marino : Paleta.crema,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.all(16),
    ),

    dividerTheme: DividerThemeData(color: linea, thickness: 1, space: 24),

    listTileTheme: ListTileThemeData(
      iconColor: secundario,
      textColor: texto,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: superficie,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: linea, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: linea, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primario, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: error, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: error, width: 1.8),
      ),
      labelStyle: textos.bodyMedium?.copyWith(color: secundario),
      hintStyle: textos.bodyMedium?.copyWith(color: secundario),
    ),
  );
}

/// Estilo común de los campos de texto.
InputDecoration decoracionCampo(
  BuildContext context, {
  required String etiqueta,
  String? ayuda,
  String? apoyo,
  Widget? sufijo,
  IconData? icono,
}) {
  final c = Theme.of(context).colorScheme;
  final t = Theme.of(context).textTheme;

  OutlineInputBorder borde(Color color, double ancho) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: color, width: ancho),
  );

  return InputDecoration(
    labelText: etiqueta,
    hintText: ayuda,
    helperText: apoyo,
    filled: true,
    fillColor: c.surface,
    prefixIcon: icono == null ? null : Icon(icono),
    suffixIcon: sufijo,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
    border: borde(c.outlineVariant, 1),
    enabledBorder: borde(c.outlineVariant, 1),
    focusedBorder: borde(c.primary, 1.8),
    errorBorder: borde(c.error, 1.2),
    focusedErrorBorder: borde(c.error, 1.8),
    errorMaxLines: 3,
    errorStyle: t.bodySmall?.copyWith(
      color: c.error,
      fontWeight: FontWeight.bold,
    ),
  );
}
