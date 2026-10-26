import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final ValueNotifier<ThemeMode> modoTema = ValueNotifier(ThemeMode.light);

class Paleta {
  static const marino = Color(0xFF030F36);
  static const periwinkle = Color(0xFF899CFC);
  static const lima = Color(0xFFB3EB07);
  static const oliva = Color(0xFF8DBF05); // solo decorativo
  static const crema = Color(0xFFFEFBE6);
  static const marinoClaro = Color(0xFF0B1A4D);
  static const textoSecundario = Color(0xFF2B3563);
  static const textoSecundarioOscuro = Color(0xFFC9D1FF);
  static const rojo = Color(0xFF9B1C1C);
  static const errorOscuro = Color(0xFFFF9E9E);
  static const ambar = Color(0xFFFFC247);
}

ThemeData construirTema(Brightness brillo) {
  final oscuro = brillo == Brightness.dark;
  final fondo = oscuro ? Paleta.marino : Paleta.crema;
  final superficie = oscuro ? Paleta.marinoClaro : Colors.white;
  final texto = oscuro ? Paleta.crema : Paleta.marino;
  final secundario =
      oscuro ? Paleta.textoSecundarioOscuro : Paleta.textoSecundario;
  final primario = oscuro ? Paleta.lima : Paleta.marino;
  final sobrePrimario = oscuro ? Paleta.marino : Paleta.crema;
  final error = oscuro ? Paleta.errorOscuro : Paleta.rojo;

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
    onError: oscuro ? Paleta.marino : Colors.white,
    surface: superficie,
    onSurface: texto,
    onSurfaceVariant: secundario,
    outline: texto,
    outlineVariant: secundario,
    surfaceContainerHighest: superficie,
  );

    final base = GoogleFonts.atkinsonHyperlegibleTextTheme(
          ThemeData(brightness: brillo).textTheme)
      .apply(bodyColor: texto, displayColor: texto);

  final textos = base.copyWith(
    headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 30, fontWeight: FontWeight.bold, height: 1.3),
    titleLarge: base.titleLarge?.copyWith(
        fontSize: 24, fontWeight: FontWeight.bold, height: 1.4),
    titleMedium: base.titleMedium?.copyWith(
        fontSize: 20, fontWeight: FontWeight.bold, height: 1.4),
    titleSmall: base.titleSmall?.copyWith(
        fontSize: 18, fontWeight: FontWeight.bold, height: 1.4),
    bodyLarge: base.bodyLarge?.copyWith(fontSize: 18, height: 1.5),
    bodyMedium: base.bodyMedium?.copyWith(fontSize: 16, height: 1.5),
    bodySmall: base.bodySmall?.copyWith(fontSize: 14, height: 1.5),
    labelLarge: base.labelLarge?.copyWith(
        fontSize: 16, fontWeight: FontWeight.bold, height: 1.4),
    labelMedium: base.labelMedium?.copyWith(
        fontSize: 14, fontWeight: FontWeight.bold, height: 1.4),
  );

  final formaBoton = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14));

  return ThemeData(
    useMaterial3: true,
    colorScheme: esquema,
    scaffoldBackgroundColor: fondo,
    textTheme: textos,
    appBarTheme: AppBarTheme(
      backgroundColor: oscuro ? Paleta.marinoClaro : Paleta.marino,
      foregroundColor: Paleta.crema,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: textos.titleLarge?.copyWith(color: Paleta.crema),
    ),
    cardTheme: CardThemeData(
      color: superficie,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: texto, width: 1.5),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: superficie,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: texto, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: primario,
        foregroundColor: sobrePrimario,
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: formaBoton,
        textStyle: textos.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: texto,
        side: BorderSide(color: texto, width: 2),
        minimumSize: const Size(64, 56),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: formaBoton,
        textStyle: textos.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primario,
        minimumSize: const Size(64, 48),
        textStyle: textos.labelLarge
            ?.copyWith(decoration: TextDecoration.underline),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: Paleta.lima,
      foregroundColor: Paleta.marino,
      elevation: 0,
      extendedTextStyle: textos.labelLarge?.copyWith(color: Paleta.marino),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: texto, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 76,
      backgroundColor: superficie,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      indicatorColor: Paleta.lima,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith((estados) => IconThemeData(
            size: 28,
            color: estados.contains(WidgetState.selected)
                ? Paleta.marino
                : texto,
          )),
      labelTextStyle: WidgetStateProperty.resolveWith((estados) =>
          GoogleFonts.atkinsonHyperlegible(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              height: 1.3,
              color: texto)),
    ),
    searchBarTheme: SearchBarThemeData(
      elevation: const WidgetStatePropertyAll<double>(0),
      backgroundColor: WidgetStatePropertyAll<Color>(superficie),
      surfaceTintColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      side: WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: texto, width: 1.5)),
      shape: WidgetStatePropertyAll<OutlinedBorder>(RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14))),
      textStyle: WidgetStatePropertyAll<TextStyle?>(textos.bodyLarge),
      hintStyle: WidgetStatePropertyAll<TextStyle?>(
          textos.bodyLarge?.copyWith(color: secundario)),
      constraints: const BoxConstraints(minHeight: 56),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 8,
      activeTrackColor: primario,
      inactiveTrackColor: const Color(0xFF6B77A8),
      thumbColor: primario,
      activeTickMarkColor: Colors.transparent,
      inactiveTickMarkColor: Colors.transparent,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
      valueIndicatorColor: primario,
      valueIndicatorTextStyle: textos.labelLarge?.copyWith(color: sobrePrimario),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: oscuro ? Paleta.lima : Paleta.marino,
      contentTextStyle: textos.bodyLarge
          ?.copyWith(color: oscuro ? Paleta.marino : Paleta.crema),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: DividerThemeData(color: secundario, thickness: 1),
    listTileTheme: ListTileThemeData(iconColor: texto),
  );
}

/// Estilo común de los campos de texto (borde grueso, error claro).
InputDecoration decoracionCampo(
  BuildContext context, {
  required String etiqueta,
  String? ayuda,
  String? apoyo,
  Widget? sufijo,
  IconData? icono,
}) {
  final c = Theme.of(context).colorScheme;
  OutlineInputBorder borde(Color color, double ancho) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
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
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: borde(c.onSurface, 1.5),
    enabledBorder: borde(c.onSurface, 1.5),
    focusedBorder: borde(c.primary, 3),
    errorBorder: borde(c.error, 2),
    focusedErrorBorder: borde(c.error, 3),
    errorMaxLines: 3,
    errorStyle: Theme.of(context)
        .textTheme
        .bodyMedium
        ?.copyWith(color: c.error, fontWeight: FontWeight.bold),
  );
}