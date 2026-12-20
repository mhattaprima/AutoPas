import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AutoPasColors {
  static const crimson = Color(0xFFD62828);
  static const crimsonDark = Color(0xFFB31D1D);
  static const crimsonSoft = Color(0xFFFEE2E2);

  static const carbon = Color(0xFF121318);
  static const carbonSurface = Color(0xFF1C1F26);
  static const carbonBorder = Color(0xFF2B303B);

  static const canvas = Color(0xFFF5F6F8);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E5EB);
  static const borderStrong = Color(0xFFCBD0DA);

  static const textPrimary = Color(0xFF111216);
  static const textSecondary = Color(0xFF525866);
  static const textMuted = Color(0xFF5B6270);
  static const onDark = Color(0xFFFFFFFF);
  static const onDarkMuted = Color(0xFF949CAE);

  static const gold = Color(0xFFF2B01E);
  static const safeFg = Color(0xFF15803D);
  static const safeBg = Color(0xFFDCFCE7);
  static const warnFg = Color(0xFF854D0E);
  static const warnBg = Color(0xFFFEF3C7);
  static const dangerFg = Color(0xFF991B1B);
  static const dangerBg = Color(0xFFFEE2E2);
  static const dangerStripe = Color(0xFFDC2626);
  static const infoFg = Color(0xFF0369A1);
  static const infoBg = Color(0xFFE0F2FE);
}

const kTabularNums = [FontFeature.tabularFigures()];

TextStyle headingStyle({
  double size = 18,
  FontWeight weight = FontWeight.w700,
  Color color = AutoPasColors.textPrimary,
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

TextStyle bodyStyle({
  double size = 13,
  FontWeight weight = FontWeight.w400,
  Color color = AutoPasColors.textSecondary,
  bool tabular = false,
  double? height,
}) =>
    GoogleFonts.inter(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      fontFeatures: tabular ? kTabularNums : null,
    );

ThemeData buildAutoPasTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AutoPasColors.canvas,
    colorScheme: const ColorScheme.light(
      primary: AutoPasColors.crimson,
      onPrimary: Colors.white,
      secondary: AutoPasColors.carbon,
      onSecondary: Colors.white,
      surface: AutoPasColors.surface,
      onSurface: AutoPasColors.textPrimary,
      error: AutoPasColors.dangerFg,
      onError: Colors.white,
      outline: AutoPasColors.border,
    ),
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      fontFamily: GoogleFonts.inter().fontFamily,
      bodyColor: AutoPasColors.textPrimary,
      displayColor: AutoPasColors.textPrimary,
    ),
    dividerColor: AutoPasColors.border,
    appBarTheme: const AppBarTheme(
      backgroundColor: AutoPasColors.carbon,
      foregroundColor: AutoPasColors.onDark,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AutoPasColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AutoPasColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AutoPasColors.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AutoPasColors.crimson, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AutoPasColors.dangerStripe),
      ),
      hintStyle: const TextStyle(color: AutoPasColors.textMuted, fontSize: 13),
    ),
  );
}
