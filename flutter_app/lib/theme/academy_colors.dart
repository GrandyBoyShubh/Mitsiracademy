import 'package:material_ui/material_ui.dart';

/// MIT Sir's Anadkat Academy — Official Logo Palette (Deep Petrol Teal & Lime Green)
abstract final class AcademyColors {
  // Brand Deep Petrol Teal
  static const Color navy = Color(0xFF0C3740);
  static const Color navyDeep = Color(0xFF07252B);
  static const Color navyElevated = Color(0xFF144B56);
  static const Color navyLight = Color(0xFF2F555D);

  // Brand Olive-Lime Green Accent
  static const Color amber = Color(0xFF6B9343);
  static const Color amberBright = Color(0xFFA5CA4A);
  static const Color amberSoft = Color(0xFFECF4D8);
  static const Color amberDark = Color(0xFF3E5B1C);

  // Light Surfaces
  static const Color scholarIvory = Color(0xFFF6F9F3);
  static const Color scholarSurfaceWhite = Color(0xFFFFFFFF);
  static const Color scholarSurfaceMuted = Color(0xFFEDF2E9);
  static const Color scholarBorder = Color(0xFFD5E0C9);

  // Light Ink
  static const Color inkPrimary = Color(0xFF0B2228);
  static const Color inkSecondary = Color(0xFF425A5F);
  static const Color inkMuted = Color(0xFF728B90);

  // Dark Surfaces (Deep Petrol Teal Canvas)
  static const Color midnightCanvas = Color(0xFF06161A);
  static const Color midnightCard = Color(0xFF0D252B);
  static const Color midnightCardHigh = Color(0xFF14343C);
  static const Color midnightBorder = Color(0xFF214A54);
  static const Color midnightInk = Color(0xFFF1F6F3);
  static const Color midnightInkSecondary = Color(0xFFB8CBC8);

  // Semantic Status Colors
  static const Color emerald = Color(0xFF2E7D32);
  static const Color emeraldContainer = Color(0xFFE4F4E5);
  static const Color emeraldDark = Color(0xFF7CE089);
  static const Color emeraldDarkContainer = Color(0xFF10371A);

  static const Color warning = Color(0xFFAD6D0A);
  static const Color warningContainer = Color(0xFFFFF4DC);
  static const Color warningDark = Color(0xFFF7C35C);
  static const Color warningDarkContainer = Color(0xFF3D2A07);

  static const Color crimson = Color(0xFFBA2D3B);
  static const Color crimsonContainer = Color(0xFFFCE8EA);
  static const Color crimsonDark = Color(0xFFFF7B87);
  static const Color crimsonDarkContainer = Color(0xFF43131A);

  static const Color indigo = Color(0xFF1E5F6E);
  static const Color indigoContainer = Color(0xFFE0EFF2);
  static const Color indigoDark = Color(0xFF6FC4D6);
  static const Color indigoDarkContainer = Color(0xFF10353E);
  static const Color goldContainerDark = Color(0xFF233610);
}

@immutable
class AcademySemanticColors extends ThemeExtension<AcademySemanticColors> {
  const AcademySemanticColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.infoContainer,
    required this.cardBorder,
    required this.goldAccent,
    required this.goldContainer,
  });

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color infoContainer;
  final Color cardBorder;
  final Color goldAccent;
  final Color goldContainer;

  static const AcademySemanticColors light = AcademySemanticColors(
    success: AcademyColors.emerald,
    successContainer: AcademyColors.emeraldContainer,
    warning: AcademyColors.warning,
    warningContainer: AcademyColors.warningContainer,
    danger: AcademyColors.crimson,
    dangerContainer: AcademyColors.crimsonContainer,
    info: AcademyColors.indigo,
    infoContainer: AcademyColors.indigoContainer,
    cardBorder: AcademyColors.scholarBorder,
    goldAccent: AcademyColors.amber,
    goldContainer: AcademyColors.amberSoft,
  );

  static const AcademySemanticColors dark = AcademySemanticColors(
    success: AcademyColors.emeraldDark,
    successContainer: AcademyColors.emeraldDarkContainer,
    warning: AcademyColors.warningDark,
    warningContainer: AcademyColors.warningDarkContainer,
    danger: AcademyColors.crimsonDark,
    dangerContainer: AcademyColors.crimsonDarkContainer,
    info: AcademyColors.indigoDark,
    infoContainer: AcademyColors.indigoDarkContainer,
    cardBorder: AcademyColors.midnightBorder,
    goldAccent: AcademyColors.amberBright,
    goldContainer: AcademyColors.goldContainerDark,
  );

  @override
  AcademySemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? info,
    Color? infoContainer,
    Color? cardBorder,
    Color? goldAccent,
    Color? goldContainer,
  }) {
    return AcademySemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      cardBorder: cardBorder ?? this.cardBorder,
      goldAccent: goldAccent ?? this.goldAccent,
      goldContainer: goldContainer ?? this.goldContainer,
    );
  }

  @override
  AcademySemanticColors lerp(
    ThemeExtension<AcademySemanticColors>? other,
    double t,
  ) {
    if (other is! AcademySemanticColors) return this;
    return AcademySemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      goldAccent: Color.lerp(goldAccent, other.goldAccent, t)!,
      goldContainer: Color.lerp(goldContainer, other.goldContainer, t)!,
    );
  }
}

extension AcademyThemeContext on BuildContext {
  AcademySemanticColors get semantic =>
      Theme.of(this).extension<AcademySemanticColors>() ??
      AcademySemanticColors.light;

  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
