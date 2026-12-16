import 'package:flutter/material.dart';

import 'cores_lastro.dart';

/// Temas Material 3 do Lastro, identidade "ouro e grafite".
///
/// Os papéis do [ColorScheme] vêm de `design/tokens/esquema-cores.md` e são
/// definidos um a um: o `fromSeed` só preenche os papéis que não estão lá.
/// Inter (embutida) em tudo; Fraunces 600 só no título das telas.
abstract final class TemaLastro {
  static const fonte = 'Inter';
  static const fonteTitulo = 'Fraunces';

  static final ColorScheme _esquemaEscuro = ColorScheme.fromSeed(
    seedColor: PaletaLastro.ouro,
    brightness: Brightness.dark,
  ).copyWith(
    primary: PaletaLastro.ouro,
    onPrimary: const Color(0xFF1A1712),
    primaryContainer: const Color(0xFF2B2418),
    onPrimaryContainer: PaletaLastro.ouroClaro,
    secondary: PaletaLastro.apoioEscuro,
    onSecondary: PaletaLastro.fundoEscuro,
    secondaryContainer: PaletaLastro.altaEscura,
    onSecondaryContainer: PaletaLastro.textoEscuro,
    error: const Color(0xFFF08A7A),
    onError: PaletaLastro.fundoEscuro,
    surface: PaletaLastro.fundoEscuro,
    onSurface: PaletaLastro.textoEscuro,
    onSurfaceVariant: PaletaLastro.apoioEscuro,
    surfaceContainerLowest: const Color(0xFF0A0908),
    surfaceContainerLow: PaletaLastro.superficieEscura,
    surfaceContainer: const Color(0xFF1B1A16),
    surfaceContainerHigh: PaletaLastro.elevadaEscura,
    surfaceContainerHighest: PaletaLastro.altaEscura,
    outline: const Color(0xFF3A372F),
    outlineVariant: PaletaLastro.bordaEscura,
    inverseSurface: PaletaLastro.textoEscuro,
    onInverseSurface: const Color(0xFF1A1712),
    surfaceTint: Colors.transparent,
  );

  static final ColorScheme _esquemaClaro = ColorScheme.fromSeed(
    seedColor: PaletaLastro.ouro,
    brightness: Brightness.light,
  ).copyWith(
    primary: PaletaLastro.ouroEscuro,
    onPrimary: Colors.white,
    primaryContainer: const Color(0xFFF3E8CF),
    onPrimaryContainer: const Color(0xFF4A3810),
    secondary: PaletaLastro.apoioClaro,
    onSecondary: Colors.white,
    secondaryContainer: PaletaLastro.altaClara,
    onSecondaryContainer: PaletaLastro.textoClaro,
    error: const Color(0xFFC8473A),
    onError: Colors.white,
    surface: PaletaLastro.fundoClaro,
    onSurface: PaletaLastro.textoClaro,
    onSurfaceVariant: PaletaLastro.apoioClaro,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: Colors.white,
    surfaceContainer: PaletaLastro.elevadaClara,
    surfaceContainerHigh: PaletaLastro.altaClara,
    surfaceContainerHighest: const Color(0xFFE9E3D6),
    outline: const Color(0xFFCFC7B6),
    outlineVariant: PaletaLastro.bordaClara,
    inverseSurface: PaletaLastro.textoClaro,
    onInverseSurface: PaletaLastro.textoEscuro,
    surfaceTint: Colors.transparent,
  );

  static ThemeData get claro => _montar(_esquemaClaro, CoresLastro.claro);
  static ThemeData get escuro => _montar(_esquemaEscuro, CoresLastro.escuro);

  /// Estilo do título das telas (AppBar): Fraunces 600.
  static TextStyle estiloTitulo(Color cor, {double tamanho = 26}) => TextStyle(
        fontFamily: fonteTitulo,
        fontSize: tamanho,
        fontWeight: FontWeight.w600,
        height: 1.15,
        letterSpacing: -0.2,
        color: cor,
      );

  static ThemeData _montar(ColorScheme e, CoresLastro cores) {
    final claro = e.brightness == Brightness.light;
    final raio14 = BorderRadius.circular(14);
    final raio16 = BorderRadius.circular(16);
    const rotuloBotao = TextStyle(
      fontFamily: fonte,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: fonte,
      colorScheme: e,
      scaffoldBackgroundColor: e.surface,
      canvasColor: e.surface,
      splashFactory: InkSparkle.splashFactory,
      extensions: [cores],
      appBarTheme: AppBarTheme(
        backgroundColor: e.surface,
        foregroundColor: e.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 20,
        toolbarHeight: 64,
        titleTextStyle: estiloTitulo(e.onSurface),
        actionsIconTheme: IconThemeData(color: e.onSurface, size: 22),
      ),
      cardTheme: CardThemeData(
        color: e.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          // Borda só no claro: no escuro o card já se destaca do fundo.
          side: claro ? BorderSide(color: e.outlineVariant) : BorderSide.none,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: e.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        indicatorColor: e.primaryContainer,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        height: 68,
        // Cinco abas cabem em celulares estreitos sem quebrar "Investimentos".
        labelPadding: EdgeInsets.zero,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 24,
            color: s.contains(WidgetState.selected) ? e.primary : cores.textoApoio,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontFamily: fonte,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: s.contains(WidgetState.selected) ? e.onSurface : cores.textoApoio,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: e.primary,
        foregroundColor: e.onPrimary,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        highlightElevation: 3,
        iconSize: 28,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: e.surfaceContainerLow,
        selectedColor: e.primaryContainer,
        disabledColor: e.surfaceContainerHigh,
        checkmarkColor: e.onPrimaryContainer,
        labelStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: e.onSurface,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: e.onPrimaryContainer,
        ),
        side: BorderSide(color: e.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        showCheckmark: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: e.surfaceContainerHigh,
        hintStyle: TextStyle(color: cores.textoFraco),
        labelStyle: TextStyle(color: cores.textoApoio),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (s) => TextStyle(
            color: s.contains(WidgetState.error)
                ? e.error
                : s.contains(WidgetState.focused)
                    ? e.primary
                    : cores.textoApoio,
          ),
        ),
        prefixIconColor: cores.textoApoio,
        suffixIconColor: cores.textoApoio,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(borderRadius: raio14, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: raio14, borderSide: BorderSide.none),
        disabledBorder: OutlineInputBorder(borderRadius: raio14, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: raio14,
          borderSide: BorderSide(color: e.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: raio14,
          borderSide: BorderSide(color: e.error, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: raio14,
          borderSide: BorderSide(color: e.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: raio16),
          textStyle: rotuloBotao,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          foregroundColor: e.onSurface,
          side: BorderSide(color: e.outline),
          shape: RoundedRectangleBorder(borderRadius: raio14),
          textStyle: rotuloBotao,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: e.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: rotuloBotao.copyWith(fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.standard,
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? e.primaryContainer
                : e.surfaceContainerLow,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? e.onPrimaryContainer
                : cores.textoApoio,
          ),
          side: WidgetStatePropertyAll(BorderSide(color: e.outlineVariant)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontFamily: fonte, fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: e.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: e.surfaceContainerLow,
        showDragHandle: true,
        dragHandleColor: e.outline,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: e.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: e.onSurface,
        ),
        contentTextStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 14,
          height: 1.45,
          color: cores.textoApoio,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: e.inverseSurface,
        contentTextStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: e.onInverseSurface,
        ),
        actionTextColor: claro ? PaletaLastro.ouro : PaletaLastro.ouroEscuro,
        shape: RoundedRectangleBorder(borderRadius: raio14),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: cores.textoApoio,
        textColor: e.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: RoundedRectangleBorder(borderRadius: raio14),
        titleTextStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: e.onSurface,
        ),
        subtitleTextStyle: TextStyle(
          fontFamily: fonte,
          fontSize: 12,
          color: cores.textoApoio,
        ),
      ),
      dividerTheme: DividerThemeData(color: e.outlineVariant, space: 1, thickness: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: e.primary,
        linearTrackColor: e.outlineVariant,
        circularTrackColor: Colors.transparent,
        linearMinHeight: 6,
        borderRadius: BorderRadius.circular(3),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? e.onPrimary : cores.textoApoio,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? e.primary : e.surfaceContainerHighest,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.transparent : e.outline,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        side: BorderSide(color: e.outline, width: 1.5),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: e.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: raio14),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: e.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: e.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: e.primary,
        selectionColor: e.primary.withValues(alpha: 0.3),
        selectionHandleColor: e.primary,
      ),
    );
  }
}
