import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aether/utils/app_theme_extensions.dart';

/// Global singleton — import from any file.
final themeProvider = ThemeProvider();

class ThemeProvider extends ChangeNotifier {
  static const String _themePrefKey = 'selected_theme';
  String _themeName = 'cyber_ethereal';

  String get themeName => _themeName;

  /// Whether the current theme uses a light brightness.
  bool get isLight => _themeName == 'nova';

  /// Resolved color palette for the active theme.
  AppThemeColors get currentColors {
    switch (_themeName) {
      case 'void':
        return AppThemeColors.voidTheme;
      case 'nova':
        return AppThemeColors.nova;
      case 'nebula':
        return AppThemeColors.nebula;
      case 'aurora':
        return AppThemeColors.aurora;
      case 'eclipse':
        return AppThemeColors.eclipse;
      case 'phantom':
        return AppThemeColors.phantom;
      case 'solstice':
        return AppThemeColors.solstice;
      default:
        return AppThemeColors.cyberEthereal;
    }
  }

  ThemeProvider() {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themePrefKey);
    if (saved != null &&
        const [
          'cyber_ethereal',
          'void',
          'nova',
          'nebula',
          'aurora',
          'eclipse',
          'phantom',
          'solstice',
        ].contains(saved)) {
      _themeName = saved;
    }
    notifyListeners();
  }

  /// Call this when the user picks a theme in settings.
  Future<void> setTheme(String name) async {
    if (_themeName == name) return;
    _themeName = name;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themePrefKey, name);
  }

  /// Build a complete [ThemeData] from the active palette.
  ThemeData buildThemeData() {
    final colors = currentColors;
    final typography = AppThemeTypography.fromColors(colors);
    final brightness = isLight ? Brightness.light : Brightness.dark;

    return ThemeData(
      scaffoldBackgroundColor: colors.background,
      brightness: brightness,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: colors.accentPrimary,
        secondary: colors.accentSecondary,
        surface: colors.bentoBackground,
        error: colors.errorPrimary,
        onPrimary: colors.background,
        onSecondary: colors.background,
        onSurface: colors.textPrimary,
        onError: Colors.white,
      ),
      extensions: [colors, typography],
      useMaterial3: true,
    );
  }
}
