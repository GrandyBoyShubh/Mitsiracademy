import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'academy_colors.dart';

abstract final class AcademyFonts {
  static const String display = 'PlayfairDisplay';
  static const String sans = 'PlusJakartaSans';
  static const String mono = 'JetBrainsMono';
}

const TextStyle kMonoMetricStyle = TextStyle(
  fontFamily: AcademyFonts.mono,
  fontWeight: FontWeight.w700,
  fontSize: 20,
  height: 1.2,
);

TextTheme _buildTextTheme(Color primaryColor, Color secondaryColor) {
  return TextTheme(
    displayLarge: TextStyle(
      fontFamily: AcademyFonts.display,
      fontWeight: FontWeight.w700,
      fontSize: 36,
      height: 42 / 36,
      letterSpacing: -0.5,
      color: primaryColor,
    ),
    displayMedium: TextStyle(
      fontFamily: AcademyFonts.display,
      fontWeight: FontWeight.w700,
      fontSize: 28,
      height: 34 / 28,
      letterSpacing: -0.25,
      color: primaryColor,
    ),
    headlineLarge: TextStyle(
      fontFamily: AcademyFonts.display,
      fontWeight: FontWeight.w600,
      fontSize: 24,
      height: 30 / 24,
      color: primaryColor,
    ),
    headlineMedium: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w700,
      fontSize: 20,
      height: 26 / 20,
      letterSpacing: -0.15,
      color: primaryColor,
    ),
    headlineSmall: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w600,
      fontSize: 18,
      height: 24 / 18,
      color: primaryColor,
    ),
    titleLarge: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w600,
      fontSize: 17,
      height: 23 / 17,
      color: primaryColor,
    ),
    titleMedium: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w600,
      fontSize: 15,
      height: 21 / 15,
      letterSpacing: 0.05,
      color: primaryColor,
    ),
    titleSmall: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w500,
      fontSize: 13,
      height: 18 / 13,
      letterSpacing: 0.1,
      color: primaryColor,
    ),
    bodyLarge: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w400,
      fontSize: 15,
      height: 22 / 15,
      color: primaryColor,
    ),
    bodyMedium: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w400,
      fontSize: 14,
      height: 20 / 14,
      color: primaryColor,
    ),
    bodySmall: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w400,
      fontSize: 12,
      height: 17 / 12,
      color: secondaryColor,
    ),
    labelLarge: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w600,
      fontSize: 14,
      height: 18 / 14,
      letterSpacing: 0.1,
      color: primaryColor,
    ),
    labelMedium: TextStyle(
      fontFamily: AcademyFonts.sans,
      fontWeight: FontWeight.w600,
      fontSize: 12,
      height: 16 / 12,
      letterSpacing: 0.3,
      color: primaryColor,
    ),
    labelSmall: TextStyle(
      fontFamily: AcademyFonts.mono,
      fontWeight: FontWeight.w500,
      fontSize: 11,
      height: 14 / 11,
      letterSpacing: 0.4,
      color: secondaryColor,
    ),
  );
}

final ColorScheme _lightColorScheme = const ColorScheme.light(
  primary: AcademyColors.navy,
  onPrimary: Colors.white,
  primaryContainer: Color(0xFFD6E6E9),
  onPrimaryContainer: AcademyColors.navyDeep,
  secondary: AcademyColors.amber,
  onSecondary: Colors.white,
  secondaryContainer: AcademyColors.amberSoft,
  onSecondaryContainer: AcademyColors.amberDark,
  tertiary: AcademyColors.indigo,
  onTertiary: Colors.white,
  tertiaryContainer: AcademyColors.indigoContainer,
  onTertiaryContainer: AcademyColors.navyDeep,
  surface: AcademyColors.scholarSurfaceWhite,
  onSurface: AcademyColors.inkPrimary,
  surfaceContainerLowest: AcademyColors.scholarSurfaceWhite,
  surfaceContainerLow: Color(0xFFF1F5EE),
  surfaceContainer: AcademyColors.scholarSurfaceMuted,
  surfaceContainerHigh: Color(0xFFE4ECDF),
  surfaceContainerHighest: Color(0xFFD5E0C9),
  onSurfaceVariant: AcademyColors.inkSecondary,
  outline: AcademyColors.scholarBorder,
  outlineVariant: Color(0xFFE4ECDF),
  error: AcademyColors.crimson,
  onError: Colors.white,
  errorContainer: AcademyColors.crimsonContainer,
  onErrorContainer: Color(0xFF5D0E16),
);

final ColorScheme _darkColorScheme = const ColorScheme.dark(
  primary: AcademyColors.amberBright,
  onPrimary: Color(0xFF0A2227),
  primaryContainer: AcademyColors.navyElevated,
  onPrimaryContainer: Color(0xFFD6EBF0),
  secondary: Color(0xFF79BCC9),
  onSecondary: Color(0xFF062127),
  secondaryContainer: Color(0xFF133B44),
  onSecondaryContainer: Color(0xFFD1EEF3),
  tertiary: AcademyColors.emeraldDark,
  onTertiary: Color(0xFF06290F),
  surface: AcademyColors.midnightCard,
  onSurface: AcademyColors.midnightInk,
  surfaceContainerLowest: Color(0xFF040F12),
  surfaceContainerLow: Color(0xFF091E23),
  surfaceContainer: AcademyColors.midnightCard,
  surfaceContainerHigh: AcademyColors.midnightCardHigh,
  surfaceContainerHighest: Color(0xFF1B414B),
  onSurfaceVariant: AcademyColors.midnightInkSecondary,
  outline: AcademyColors.midnightBorder,
  outlineVariant: Color(0xFF15363E),
  error: AcademyColors.crimsonDark,
  onError: Color(0xFF3E080F),
  errorContainer: AcademyColors.crimsonDarkContainer,
  onErrorContainer: Color(0xFFFFDADE),
);

ThemeData buildAcademyLightTheme() => _buildTheme(
      colorScheme: _lightColorScheme,
      semantic: AcademySemanticColors.light,
      scaffoldBackground: AcademyColors.scholarIvory,
    );

ThemeData buildAcademyDarkTheme() => _buildTheme(
      colorScheme: _darkColorScheme,
      semantic: AcademySemanticColors.dark,
      scaffoldBackground: AcademyColors.midnightCanvas,
    );

ThemeData _buildTheme({
  required ColorScheme colorScheme,
  required AcademySemanticColors semantic,
  required Color scaffoldBackground,
}) {
  final textTheme = _buildTextTheme(
    colorScheme.onSurface,
    colorScheme.onSurfaceVariant,
  );
  return ThemeData(
    useMaterial3: true,
    brightness: colorScheme.brightness,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: scaffoldBackground,
    textTheme: textTheme,
    fontFamily: AcademyFonts.sans,
    extensions: [semantic],
    cardTheme: CardThemeData(
      color: colorScheme.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: semantic.cardBorder),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: semantic.cardBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: semantic.cardBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size(0, 48),
        textStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        side: BorderSide(color: semantic.cardBorder),
        minimumSize: const Size(0, 46),
        textStyle: textTheme.labelLarge,
      ),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      side: BorderSide(color: semantic.cardBorder),
      selectedColor: colorScheme.primaryContainer,
      labelStyle: textTheme.labelMedium,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return textTheme.labelSmall?.copyWith(
          fontFamily: AcademyFonts.sans,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color:
              selected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.primaryContainer,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dividerTheme: DividerThemeData(
      color: semantic.cardBorder,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

class ThemeController extends ChangeNotifier {
  ThemeController({SharedPreferences? prefs}) : _prefs = prefs {
    if (prefs != null && prefs.containsKey(_prefKey)) {
      _overrideDark = prefs.getBool(_prefKey);
    }
  }

  static const String _prefKey = 'academy_dark_mode';
  SharedPreferences? _prefs;
  bool? _overrideDark;

  bool? get overrideDark => _overrideDark;

  ThemeMode get themeMode {
    if (_overrideDark == null) return ThemeMode.system;
    return _overrideDark! ? ThemeMode.dark : ThemeMode.light;
  }

  bool isDark(BuildContext context) {
    if (_overrideDark != null) return _overrideDark!;
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }

  Future<void> init(SharedPreferences prefs) async {
    _prefs = prefs;
    if (prefs.containsKey(_prefKey)) {
      _overrideDark = prefs.getBool(_prefKey);
      notifyListeners();
    }
  }

  Future<void> setDark(bool dark) async {
    _overrideDark = dark;
    notifyListeners();
    await _prefs?.setBool(_prefKey, dark);
  }

  Future<void> toggle(BuildContext context) => setDark(!isDark(context));
}

class ThemeModeIconButton extends StatelessWidget {
  const ThemeModeIconButton({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ThemeController>();
    final dark = controller.isDark(context);
    return IconButton(
      key: const Key('theme_mode_toggle'),
      tooltip: dark ? 'Switch to light mode' : 'Switch to dark mode',
      onPressed: () => controller.toggle(context),
      icon: Icon(
        dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        color: color ?? context.colors.onSurface,
      ),
    );
  }
}
