import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color background;
  final Color bentoBackground;
  final Color bentoBorder;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color onSurface;
  final Color surfaceOverlay;
  final Color particleColor;
  final Color warningPrimary;
  final Color warningSecondary;
  final Color vignetteDark;
  final Color textPrimary;
  final Color textSecondary;
  final Color errorPrimary;
  final Color errorSecondary;

  const AppThemeColors({
    required this.background,
    required this.bentoBackground,
    required this.bentoBorder,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.onSurface,
    required this.surfaceOverlay,
    required this.particleColor,
    required this.warningPrimary,
    required this.warningSecondary,
    required this.vignetteDark,
    required this.textPrimary,
    required this.textSecondary,
    required this.errorPrimary,
    required this.errorSecondary,
  });

  @override
  ThemeExtension<AppThemeColors> copyWith({
    Color? background,
    Color? bentoBackground,
    Color? bentoBorder,
    Color? accentPrimary,
    Color? accentSecondary,
    Color? onSurface,
    Color? surfaceOverlay,
    Color? particleColor,
    Color? warningPrimary,
    Color? warningSecondary,
    Color? vignetteDark,
    Color? textPrimary,
    Color? textSecondary,
    Color? errorPrimary,
    Color? errorSecondary,
  }) {
    return AppThemeColors(
      background: background ?? this.background,
      bentoBackground: bentoBackground ?? this.bentoBackground,
      bentoBorder: bentoBorder ?? this.bentoBorder,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      onSurface: onSurface ?? this.onSurface,
      surfaceOverlay: surfaceOverlay ?? this.surfaceOverlay,
      particleColor: particleColor ?? this.particleColor,
      warningPrimary: warningPrimary ?? this.warningPrimary,
      warningSecondary: warningSecondary ?? this.warningSecondary,
      vignetteDark: vignetteDark ?? this.vignetteDark,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      errorPrimary: errorPrimary ?? this.errorPrimary,
      errorSecondary: errorSecondary ?? this.errorSecondary,
    );
  }

  @override
  ThemeExtension<AppThemeColors> lerp(
    covariant ThemeExtension<AppThemeColors>? other,
    double t,
  ) {
    if (other is! AppThemeColors) {
      return this;
    }
    return AppThemeColors(
      background: Color.lerp(background, other.background, t)!,
      bentoBackground: Color.lerp(bentoBackground, other.bentoBackground, t)!,
      bentoBorder: Color.lerp(bentoBorder, other.bentoBorder, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      onSurface: Color.lerp(onSurface, other.onSurface, t)!,
      surfaceOverlay: Color.lerp(surfaceOverlay, other.surfaceOverlay, t)!,
      particleColor: Color.lerp(particleColor, other.particleColor, t)!,
      warningPrimary: Color.lerp(warningPrimary, other.warningPrimary, t)!,
      warningSecondary: Color.lerp(
        warningSecondary,
        other.warningSecondary,
        t,
      )!,
      vignetteDark: Color.lerp(vignetteDark, other.vignetteDark, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      errorPrimary: Color.lerp(errorPrimary, other.errorPrimary, t)!,
      errorSecondary: Color.lerp(errorSecondary, other.errorSecondary, t)!,
    );
  }

  
  static const AppThemeColors cyberEthereal = AppThemeColors(
    background: Color(0xFF04060A),
    bentoBackground: Color(0xFF0C1017),
    bentoBorder: Color(0x0CFFFFFF),
    accentPrimary: Color(0xFFF2E3C6),
    accentSecondary: Color(0xFF6DE8D5),
    onSurface: Color(0xFFFFFFFF),
    surfaceOverlay: Color(0x0DFFFFFF),
    particleColor: Color(0xFFFFFFFF),
    warningPrimary: Color(0xFFFFAB40),
    warningSecondary: Color(0xFFFF5722),
    vignetteDark: Color(0xFF07080A),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF9EA7B0),
    errorPrimary: Color(0xFFE57373),
    errorSecondary: Color(0xFFB71C1C),
  );

  static const AppThemeColors voidTheme = AppThemeColors(
    background: Color(0xFF030305),
    bentoBackground: Color(0xFF09090E),
    bentoBorder: Color(0x14FFFFFF),
    accentPrimary: Color(0xFFD4D4DC),
    accentSecondary: Color(0xFF6E7179),
    onSurface: Color(0xFFF0F0F5),
    surfaceOverlay: Color(0x0DFFFFFF),
    particleColor: Color(0xFFF0F0F5),
    warningPrimary: Color(0xFFFFAB40),
    warningSecondary: Color(0xFFFF5722),
    vignetteDark: Color(0xFF07080A),
    textPrimary: Color(0xFFF0F0F5),
    textSecondary: Color(0xFF606468),
    errorPrimary: Color(0xFFD32F2F),
    errorSecondary: Color(0xFF9A0007),
  );

  static const AppThemeColors nova = AppThemeColors(
    background: Color(0xFFF4F6F9),
    bentoBackground: Color(0xFFFFFFFF),
    bentoBorder: Color(0x1A000000),
    accentPrimary: Color(0xFFD4AF37),
    accentSecondary: Color(0xFF00ACC1),
    onSurface: Color(0xFF1E293B),
    surfaceOverlay: Color(0x140F172A),
    particleColor: Color(0xFFD4AF37),
    warningPrimary: Color(0xFFE67E22),
    warningSecondary: Color(0xFFD35400),
    vignetteDark: Color(0xFFCBD5E1),
    textPrimary: Color(0xFF1E293B),
    textSecondary: Color(0xFF64748B),
    errorPrimary: Color(0xFFD32F2F),
    errorSecondary: Color(0xFFB71C1C),
  );

  static const AppThemeColors nebula = AppThemeColors(
    background: Color(0xFF06050F),
    bentoBackground: Color(0xFF0E0C1A),
    bentoBorder: Color(0x0DFFFFFF),
    accentPrimary: Color(0xFFD4A0C7),
    accentSecondary: Color(0xFF8B9CF7),
    onSurface: Color(0xFFF3F0F8),
    surfaceOverlay: Color(0x0DFFFFFF),
    particleColor: Color(0xFFF3F0F8),
    warningPrimary: Color(0xFFFFAB40),
    warningSecondary: Color(0xFFFF5722),
    vignetteDark: Color(0xFF07080A),
    textPrimary: Color(0xFFF3F0F8),
    textSecondary: Color(0xFF8A8498),
    errorPrimary: Color(0xFFE57373),
    errorSecondary: Color(0xFFB71C1C),
  );

  static const AppThemeColors aurora = AppThemeColors(
    background: Color(0xFF040810),
    bentoBackground: Color(0xFF0A1018),
    bentoBorder: Color(0x0CFFFFFF),
    accentPrimary: Color(0xFF7CFCB5),
    accentSecondary: Color(0xFFB494E8),
    onSurface: Color(0xFFECF4F0),
    surfaceOverlay: Color(0x0DFFFFFF),
    particleColor: Color(0xFFECF4F0),
    warningPrimary: Color(0xFFFFAB40),
    warningSecondary: Color(0xFFFF5722),
    vignetteDark: Color(0xFF07080A),
    textPrimary: Color(0xFFECF4F0),
    textSecondary: Color(0xFF7E9A8E),
    errorPrimary: Color(0xFFE57373),
    errorSecondary: Color(0xFFB71C1C),
  );

  static const AppThemeColors eclipse = AppThemeColors(
    background: Color(0xFF080605),
    bentoBackground: Color(0xFF110E0C),
    bentoBorder: Color(0x10FFFFFF),
    accentPrimary: Color(0xFFE8B88A),
    accentSecondary: Color(0xFFBF6B7B),
    onSurface: Color(0xFFF5F0EB),
    surfaceOverlay: Color(0x0DFFFFFF),
    particleColor: Color(0xFFF5F0EB),
    warningPrimary: Color(0xFFFFAB40),
    warningSecondary: Color(0xFFFF5722),
    vignetteDark: Color(0xFF07080A),
    textPrimary: Color(0xFFF5F0EB),
    textSecondary: Color(0xFF968A80),
    errorPrimary: Color(0xFFE57373),
    errorSecondary: Color(0xFFB71C1C),
  );

  static const AppThemeColors phantom = AppThemeColors(
    background: Color(0xFF050608),
    bentoBackground: Color(0xFF0B0D12),
    bentoBorder: Color(0x0EFFFFFF),
    accentPrimary: Color(0xFFCDD8E4),
    accentSecondary: Color(0xFF7A99B8),
    onSurface: Color(0xFFF0F4F8),
    surfaceOverlay: Color(0x0DFFFFFF),
    particleColor: Color(0xFFF0F4F8),
    warningPrimary: Color(0xFFFFAB40),
    warningSecondary: Color(0xFFFF5722),
    vignetteDark: Color(0xFF07080A),
    textPrimary: Color(0xFFF0F4F8),
    textSecondary: Color(0xFF6B7D8D),
    errorPrimary: Color(0xFFCF6679),
    errorSecondary: Color(0xFF93000A),
  );

  static const AppThemeColors solstice = AppThemeColors(
    background: Color(0xFF060710),
    bentoBackground: Color(0xFF0C0E18),
    bentoBorder: Color(0x0CFFFFFF),
    accentPrimary: Color(0xFFFFCF9D),
    accentSecondary: Color(0xFF6DA8D1),
    onSurface: Color(0xFFFFF8F0),
    surfaceOverlay: Color(0x0DFFFFFF),
    particleColor: Color(0xFFFFF8F0),
    warningPrimary: Color(0xFFFFAB40),
    warningSecondary: Color(0xFFFF5722),
    vignetteDark: Color(0xFF07080A),
    textPrimary: Color(0xFFFFF8F0),
    textSecondary: Color(0xFF8E96A4),
    errorPrimary: Color(0xFFE57373),
    errorSecondary: Color(0xFFB71C1C),
  );
}

class AppThemeTypography extends ThemeExtension<AppThemeTypography> {
  final TextStyle h1;
  final TextStyle h2;
  final TextStyle body;
  final TextStyle caption;

  const AppThemeTypography({
    required this.h1,
    required this.h2,
    required this.body,
    required this.caption,
  });

  @override
  ThemeExtension<AppThemeTypography> copyWith({
    TextStyle? h1,
    TextStyle? h2,
    TextStyle? body,
    TextStyle? caption,
  }) {
    return AppThemeTypography(
      h1: h1 ?? this.h1,
      h2: h2 ?? this.h2,
      body: body ?? this.body,
      caption: caption ?? this.caption,
    );
  }

  @override
  ThemeExtension<AppThemeTypography> lerp(
    covariant ThemeExtension<AppThemeTypography>? other,
    double t,
  ) {
    if (other is! AppThemeTypography) {
      return this;
    }
    return AppThemeTypography(
      h1: TextStyle.lerp(h1, other.h1, t)!,
      h2: TextStyle.lerp(h2, other.h2, t)!,
      body: TextStyle.lerp(body, other.body, t)!,
      caption: TextStyle.lerp(caption, other.caption, t)!,
    );
  }

  static AppThemeTypography fromColors(AppThemeColors colors) {
    return AppThemeTypography(
      h1: GoogleFonts.plusJakartaSans(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
        letterSpacing: -0.5,
      ),
      h2: GoogleFonts.spaceGrotesk(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
        letterSpacing: -0.2,
      ),
      body: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
        height: 1.4,
      ),
      caption: GoogleFonts.spaceGrotesk(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: colors.textSecondary,
        letterSpacing: 0.2,
      ),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeColors get colors => Theme.of(this).extension<AppThemeColors>()!;
  AppThemeTypography get typography =>
      Theme.of(this).extension<AppThemeTypography>()!;
}
