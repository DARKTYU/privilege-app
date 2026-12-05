import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// How the app decides between its light and dark colors.
enum AppearanceMode {
  system('system'),
  light('light'),
  dark('dark');

  const AppearanceMode(this.id);

  final String id;

  static AppearanceMode fromId(String? id) => AppearanceMode.values.firstWhere(
        (mode) => mode.id == id,
        orElse: () => AppearanceMode.system,
      );
}

/// One complete set of colors for a theme in either light or dark mode.
@immutable
class ThemePalette {
  const ThemePalette({
    required this.brightness,
    required this.background,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.surface,
    required this.elevatedSurface,
    required this.outline,
    required this.text,
    required this.mutedText,
    required this.success,
    required this.error,
    required this.info,
    required this.warmAccent,
    required this.coolAccent,
    required this.violetAccent,
    required this.smallTextAccent,
  });

  final Brightness brightness;
  final Color background;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color onSecondary;
  final Color surface;
  final Color elevatedSurface;
  final Color outline;
  final Color text;
  final Color mutedText;
  final Color success;
  final Color error;
  final Color info;
  final Color warmAccent;
  final Color coolAccent;
  final Color violetAccent;
  final Color smallTextAccent;
}

// Light versions of the four themes. Every text color was checked for at
// least 4.5:1 contrast on the background, card and raised-card colors.
const _privilegeLight = ThemePalette(
  brightness: Brightness.light,
  background: Color(0xFFF7F4EE),
  primary: Color(0xFFB91C46),
  onPrimary: Colors.white,
  secondary: Color(0xFF8A5300),
  onSecondary: Colors.white,
  surface: Color(0xFFFFFFFF),
  elevatedSurface: Color(0xFFF1ECE3),
  outline: Color(0xFFD8D0C2),
  text: Color(0xFF1B1A1F),
  mutedText: Color(0xFF5B6170),
  success: Color(0xFF13692F),
  error: Color(0xFFB42318),
  info: Color(0xFF1D4ED8),
  warmAccent: Color(0xFF9A4208),
  coolAccent: Color(0xFF0B6680),
  violetAccent: Color(0xFF6D28D9),
  smallTextAccent: Color(0xFFA3153B),
);

const _oceanLight = ThemePalette(
  brightness: Brightness.light,
  background: Color(0xFFF0F7F9),
  primary: Color(0xFF087E8B),
  onPrimary: Colors.white,
  secondary: Color(0xFF0A5F69),
  onSecondary: Colors.white,
  surface: Color(0xFFFFFFFF),
  elevatedSurface: Color(0xFFE2EFF2),
  outline: Color(0xFFBCD4DA),
  text: Color(0xFF0B2530),
  mutedText: Color(0xFF46606C),
  success: Color(0xFF13692F),
  error: Color(0xFFB42318),
  info: Color(0xFF1D4ED8),
  warmAccent: Color(0xFF9A4208),
  coolAccent: Color(0xFF0B6680),
  violetAccent: Color(0xFF6D28D9),
  smallTextAccent: Color(0xFF0A5F69),
);

const _forestLight = ThemePalette(
  brightness: Brightness.light,
  background: Color(0xFFF1F7F2),
  primary: Color(0xFF167A4A),
  onPrimary: Colors.white,
  secondary: Color(0xFF0F5C37),
  onSecondary: Colors.white,
  surface: Color(0xFFFFFFFF),
  elevatedSurface: Color(0xFFE2EFE6),
  outline: Color(0xFFBFD5C5),
  text: Color(0xFF0E2318),
  mutedText: Color(0xFF465F50),
  success: Color(0xFF13692F),
  error: Color(0xFFB42318),
  info: Color(0xFF1D4ED8),
  warmAccent: Color(0xFF9A4208),
  coolAccent: Color(0xFF0B6680),
  violetAccent: Color(0xFF6D28D9),
  smallTextAccent: Color(0xFF0F5C37),
);

const _violetLight = ThemePalette(
  brightness: Brightness.light,
  background: Color(0xFFF7F4FC),
  primary: Color(0xFF7950C8),
  onPrimary: Colors.white,
  secondary: Color(0xFF5A33A6),
  onSecondary: Colors.white,
  surface: Color(0xFFFFFFFF),
  elevatedSurface: Color(0xFFEDE7F7),
  outline: Color(0xFFD2C7E5),
  text: Color(0xFF1D1530),
  mutedText: Color(0xFF5A4F70),
  success: Color(0xFF13692F),
  error: Color(0xFFB42318),
  info: Color(0xFF1D4ED8),
  warmAccent: Color(0xFF9A4208),
  coolAccent: Color(0xFF0B6680),
  violetAccent: Color(0xFF6D28D9),
  smallTextAccent: Color(0xFF5A33A6),
);

enum AppThemePreset {
  privilege(
    id: 'privilege',
    label: 'Privilege',
    description: 'Crimson energy with a premium gold finish',
    background: Color(0xFF0B0D12),
    primary: Color(0xFFB91C46),
    secondary: Color(0xFFF5B942),
    surface: Color(0xFF121722),
    elevatedSurface: Color(0xFF1B2230),
    outline: Color(0xFF30394A),
    text: Color(0xFFF3F5F8),
    mutedText: Color(0xFFA6B0C0),
    success: Color(0xFF32D399),
    error: Color(0xFFFB7185),
    info: Color(0xFF60A5FA),
    warmAccent: Color(0xFFFB923C),
    coolAccent: Color(0xFF22D3EE),
    violetAccent: Color(0xFFA78BFA),
  ),
  ocean(
    id: 'ocean',
    label: 'Deep Ocean',
    description: 'Midnight blue with bright, clear aqua',
    background: Color(0xFF071521),
    primary: Color(0xFF087E8B),
    secondary: Color(0xFF51D7E5),
    surface: Color(0xFF0D1E2B),
    elevatedSurface: Color(0xFF142A38),
    outline: Color(0xFF284554),
    text: Color(0xFFECF8FA),
    mutedText: Color(0xFFA0BAC6),
    success: Color(0xFF45D6A0),
    error: Color(0xFFFF7B88),
    info: Color(0xFF65AFFF),
    warmAccent: Color(0xFFFFB454),
    coolAccent: Color(0xFF58DCEB),
    violetAccent: Color(0xFFB9A6FF),
  ),
  forest(
    id: 'forest',
    label: 'Evergreen',
    description: 'Deep evergreen with a fresh mint spark',
    background: Color(0xFF081813),
    primary: Color(0xFF188653),
    secondary: Color(0xFF83E0A6),
    surface: Color(0xFF10241C),
    elevatedSurface: Color(0xFF183328),
    outline: Color(0xFF2A4A3A),
    text: Color(0xFFECF8F0),
    mutedText: Color(0xFFA4BBAA),
    success: Color(0xFF70D49A),
    error: Color(0xFFFF8181),
    info: Color(0xFF75B8FF),
    warmAccent: Color(0xFFFFB45C),
    coolAccent: Color(0xFF5ADBC0),
    violetAccent: Color(0xFFB6A0FF),
  ),
  violet(
    id: 'violet',
    label: 'Violet Edge',
    description: 'Graphite plum with a luminous violet glow',
    background: Color(0xFF110C1C),
    primary: Color(0xFF7950C8),
    secondary: Color(0xFFC6A7FF),
    surface: Color(0xFF1A1428),
    elevatedSurface: Color(0xFF261D38),
    outline: Color(0xFF3C3052),
    text: Color(0xFFF4EEFF),
    mutedText: Color(0xFFB7A9C9),
    success: Color(0xFF56D6A0),
    error: Color(0xFFFF8297),
    info: Color(0xFF79B6FF),
    warmAccent: Color(0xFFFFA96B),
    coolAccent: Color(0xFF50D5E8),
    violetAccent: Color(0xFFD0AEFF),
  );

  const AppThemePreset({
    required this.id,
    required this.label,
    required this.description,
    required this.background,
    required this.primary,
    required this.secondary,
    required this.surface,
    required this.elevatedSurface,
    required this.outline,
    required this.text,
    required this.mutedText,
    required this.success,
    required this.error,
    required this.info,
    required this.warmAccent,
    required this.coolAccent,
    required this.violetAccent,
  });

  final String id;
  final String label;
  final String description;
  final Color background;
  final Color primary;
  final Color secondary;
  final Color surface;
  final Color elevatedSurface;
  final Color outline;
  final Color text;
  final Color mutedText;
  final Color success;
  final Color error;
  final Color info;
  final Color warmAccent;
  final Color coolAccent;
  final Color violetAccent;

  /// Dark-mode colors (the original look of each theme).
  Color get smallTextAccent => const Color(0xFFFFA3B1);

  ThemePalette get darkPalette => ThemePalette(
        brightness: Brightness.dark,
        background: background,
        primary: primary,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: Colors.black,
        surface: surface,
        elevatedSurface: elevatedSurface,
        outline: outline,
        text: text,
        mutedText: mutedText,
        success: success,
        error: error,
        info: info,
        warmAccent: warmAccent,
        coolAccent: coolAccent,
        violetAccent: violetAccent,
        smallTextAccent: smallTextAccent,
      );

  ThemePalette get lightPalette {
    switch (this) {
      case AppThemePreset.privilege:
        return _privilegeLight;
      case AppThemePreset.ocean:
        return _oceanLight;
      case AppThemePreset.forest:
        return _forestLight;
      case AppThemePreset.violet:
        return _violetLight;
    }
  }

  ThemePalette palette(Brightness brightness) =>
      brightness == Brightness.dark ? darkPalette : lightPalette;

  static AppThemePreset fromId(String? id) => AppThemePreset.values.firstWhere(
        (preset) => preset.id == id,
        orElse: () => AppThemePreset.privilege,
      );
}

class ThemeSettings extends ChangeNotifier {
  static const _preferenceKey = 'privilege_theme_preset';
  static const _modeKey = 'privilege_appearance_mode';

  AppThemePreset selected = AppThemePreset.privilege;
  AppearanceMode mode = AppearanceMode.system;

  /// The phone's own light/dark setting. The app keeps this up to date; it
  /// starts as dark so the original look is used until the phone is asked.
  Brightness platformBrightness = Brightness.dark;

  /// The brightness the app is really using right now.
  Brightness get brightness {
    switch (mode) {
      case AppearanceMode.light:
        return Brightness.light;
      case AppearanceMode.dark:
        return Brightness.dark;
      case AppearanceMode.system:
        return platformBrightness;
    }
  }

  ThemePalette get palette => selected.palette(brightness);

  Future<void> restore() async {
    final preferences = await SharedPreferences.getInstance();
    selected = AppThemePreset.fromId(preferences.getString(_preferenceKey));
    mode = AppearanceMode.fromId(preferences.getString(_modeKey));
  }

  Future<void> select(AppThemePreset preset) async {
    if (selected == preset) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey, preset.id);
    selected = preset;
    notifyListeners();
  }

  Future<void> selectMode(AppearanceMode next) async {
    if (mode == next) return;
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_modeKey, next.id);
    mode = next;
    notifyListeners();
  }

  /// Called when the phone switches between light and dark.
  void syncPlatformBrightness(Brightness value) {
    if (platformBrightness == value) return;
    platformBrightness = value;
    if (mode == AppearanceMode.system) notifyListeners();
  }
}

final themeSettings = ThemeSettings();
