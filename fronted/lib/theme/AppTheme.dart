import 'package:flutter/material.dart';

/// Paleta tomada de los prototipos HTML "morado intenso" (FEM_Pantallas_HTML).
class AppColors {
  // Marca
  static const primario = Color(0xFF6B4FD8); // appbar, avatar, botón lavanda
  static const primarioOscuro = Color(0xFF4F35B8); // bordes de foco, switches
  static const tinta = Color(0xFF2E2560); // texto sobre lavanda claro
  static const lavandaSuave = Color(0xFFF4F0FC); // tarjeta seleccionada

  // Superficies
  static const fondo = Color(0xFFFAF8FC);
  static const fondoExterior = Color(0xFFEFEBF5);
  static const superficie = Color(0xFFFFFFFF);
  static const borde = Color(0xFFE6E0F0);
  static const bordeInput = Color(0xFFDDD6EB);
  static const divisor = Color(0xFFEFEAF7);

  // Texto
  static const texto = Color(0xFF26233A);
  static const textoMedio = Color(0xFF4A4666);
  static const textoSuave = Color(0xFF6A6584);
  static const textoDeshabilitado = Color(0xFF8C86A4);

  // Verde (acción principal)
  static const verde = Color(0xFFA9DFC1);
  static const verdeFondo = Color(0xFFDDF3E7);
  static const verdeTexto = Color(0xFF15412D);

  // Ámbar
  static const ambarFondo = Color(0xFFFFE3C7);
  static const ambarTexto = Color(0xFF7A3E00);
  static const ambarBanner = Color(0xFFFFF4DC);
  static const ambarBorde = Color(0xFFF0D9A0);
  static const ambarBannerTexto = Color(0xFF5C4200);
  static const ambarBarra = Color(0xFFF6CE9A);

  // Azul
  static const azulFondo = Color(0xFFDCEBFA);
  static const azulTexto = Color(0xFF163A63);
  static const azulBorde = Color(0xFF9AC2EA);

  // Neutro
  static const neutroFondo = Color(0xFFEEEAF5);

  // Rojo
  static const rojoFondo = Color(0xFFFBE0E3);
  static const rojoTexto = Color(0xFF7A2634);
  static const rojoBorde = Color(0xFFF4B9C1);
  static const rojoError = Color(0xFFD97A87);
}

class AppTheme {
  static ThemeData get claro {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primario,
        primary: AppColors.primario,
        surface: AppColors.fondo,
        error: AppColors.rojoTexto,
      ),
      scaffoldBackgroundColor: AppColors.fondo,
    );

    OutlineInputBorder borde(Color c, [double w = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: c, width: w),
        );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.texto,
        displayColor: AppColors.texto,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primario,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: Colors.white),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.superficie,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: borde(AppColors.bordeInput),
        enabledBorder: borde(AppColors.bordeInput),
        focusedBorder: borde(AppColors.primarioOscuro, 2),
        errorBorder: borde(AppColors.rojoError, 1.5),
        focusedErrorBorder: borde(AppColors.rojoError, 2),
        disabledBorder: borde(AppColors.bordeInput),
        labelStyle: const TextStyle(color: AppColors.textoMedio, fontWeight: FontWeight.w600),
        hintStyle: const TextStyle(color: AppColors.textoSuave),
        errorStyle: const TextStyle(color: AppColors.rojoTexto, fontWeight: FontWeight.w500),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.verde,
          foregroundColor: AppColors.verdeTexto,
          disabledBackgroundColor: AppColors.neutroFondo,
          disabledForegroundColor: AppColors.textoDeshabilitado,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textoMedio,
          minimumSize: const Size.fromHeight(48),
          side: const BorderSide(color: AppColors.bordeInput),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.verde,
        foregroundColor: AppColors.verdeTexto,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all(Colors.white),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.primarioOscuro : AppColors.bordeInput,
        ),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divisor, thickness: 1, space: 1),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.fondo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}
