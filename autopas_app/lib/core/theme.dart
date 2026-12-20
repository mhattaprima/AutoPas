import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// AutoPas v2 — Papan Tarif & Jadwal Bengkel tokens (light daylight workshop).
class AutoPasColors {
  static const ground = Color(0xFFF7F6F2);
  static const tonal = Color(0xFFEFECE5);
  static const surface = Color(0xFFFFFFFF);
  static const hairline = Color(0xFFD8D6CE);
  static const track = Color(0xFFDFDDD5);

  static const ink = Color(0xFF141619);
  static const textSecondary = Color(0xFF3D3D38);
  static const textMuted = Color(0xFF5C5B55);

  static const crimson = Color(0xFFC81E24);
  static const warn = Color(0xFF92400E);
  static const safe = Color(0xFF166534);
}

const kTabularNums = [FontFeature.tabularFigures()];

TextStyle headingStyle({
  double size = 18,
  FontWeight weight = FontWeight.w700,
  Color color = AutoPasColors.ink,
  bool tabular = false,
  double? letterSpacing,
  double? height,
}) =>
    GoogleFonts.barlowSemiCondensed(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: tabular ? kTabularNums : null,
    );

TextStyle bodyStyle({
  double size = 13,
  FontWeight weight = FontWeight.w400,
  Color color = AutoPasColors.textSecondary,
  bool tabular = false,
  double? height,
}) =>
    GoogleFonts.figtree(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      fontFeatures: tabular ? kTabularNums : null,
    );

ThemeData buildAutoPasTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AutoPasColors.ground,
    colorScheme: const ColorScheme.light(
      primary: AutoPasColors.crimson,
      onPrimary: Colors.white,
      secondary: AutoPasColors.ink,
      onSecondary: Colors.white,
      surface: AutoPasColors.surface,
      onSurface: AutoPasColors.ink,
      error: AutoPasColors.crimson,
      onError: Colors.white,
      outline: AutoPasColors.hairline,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: GoogleFonts.figtree().fontFamily,
      bodyColor: AutoPasColors.ink,
      displayColor: AutoPasColors.ink,
    ),
    dividerColor: AutoPasColors.hairline,
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AutoPasColors.ink,
      contentTextStyle: TextStyle(color: Colors.white, fontSize: 13),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AutoPasColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AutoPasColors.hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AutoPasColors.hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AutoPasColors.ink, width: 1.25),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AutoPasColors.crimson),
      ),
      hintStyle: const TextStyle(color: AutoPasColors.textMuted, fontSize: 13.5),
    ),
  );
}
