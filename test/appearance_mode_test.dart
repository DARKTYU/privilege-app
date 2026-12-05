import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privilege/l10n/app_localizations.dart';
import 'package:privilege/main.dart';
import 'package:privilege/screens/login.dart';
import 'package:privilege/screens/settings.dart';
import 'package:privilege/state.dart';
import 'package:privilege/theme_settings.dart';
import 'package:privilege/ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

double _contrast(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  return (l1 > l2 ? l1 + 0.05 : l2 + 0.05) / (l1 > l2 ? l2 + 0.05 : l1 + 0.05);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    themeSettings.selected = AppThemePreset.privilege;
    themeSettings.mode = AppearanceMode.system;
    themeSettings.platformBrightness = Brightness.dark;
    appState.restoring = false;
    appState.loggedIn = false;
    appState.onboardingDone = false;
  });

  tearDown(() {
    themeSettings.selected = AppThemePreset.privilege;
    themeSettings.mode = AppearanceMode.system;
    themeSettings.platformBrightness = Brightness.dark;
  });

  group('appearance setting', () {
    test('System is the default and unknown saved values fall back to it', () {
      expect(AppearanceMode.fromId(null), AppearanceMode.system);
      expect(AppearanceMode.fromId('nonsense'), AppearanceMode.system);
      for (final mode in AppearanceMode.values) {
        expect(AppearanceMode.fromId(mode.id), mode);
      }
      expect(ThemeSettings().mode, AppearanceMode.system);
    });

    test('choice is saved on the device and restored', () async {
      final settings = ThemeSettings();
      await settings.selectMode(AppearanceMode.dark);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('privilege_appearance_mode'), 'dark');

      final restored = ThemeSettings();
      await restored.restore();
      expect(restored.mode, AppearanceMode.dark);

      await prefs.setString('privilege_appearance_mode', 'broken');
      await restored.restore();
      expect(restored.mode, AppearanceMode.system);
    });

    test('light and dark ignore the phone; system follows it', () {
      final settings = ThemeSettings()..platformBrightness = Brightness.light;
      expect(settings.brightness, Brightness.light);
      settings.mode = AppearanceMode.dark;
      expect(settings.brightness, Brightness.dark);
      settings.mode = AppearanceMode.light;
      settings.platformBrightness = Brightness.dark;
      expect(settings.brightness, Brightness.light);
      settings.mode = AppearanceMode.system;
      expect(settings.brightness, Brightness.dark);
      settings.platformBrightness = Brightness.light;
      expect(settings.brightness, Brightness.light);
    });

    test('a phone switch only repaints the app in System mode', () {
      final settings = ThemeSettings();
      var calls = 0;
      settings.addListener(() => calls++);

      settings.syncPlatformBrightness(Brightness.light);
      expect(calls, 1);
      settings.syncPlatformBrightness(Brightness.light);
      expect(calls, 1, reason: 'no change, no repaint');

      settings.mode = AppearanceMode.dark;
      settings.syncPlatformBrightness(Brightness.dark);
      expect(calls, 1, reason: 'Dark mode ignores the phone');
    });

    test('shared color getters follow the chosen mode', () {
      themeSettings.mode = AppearanceMode.dark;
      expect(kBg, AppThemePreset.privilege.background);
      expect(kCard, AppThemePreset.privilege.surface);
      themeSettings.mode = AppearanceMode.light;
      expect(kBg, AppThemePreset.privilege.lightPalette.background);
      expect(kCard, AppThemePreset.privilege.lightPalette.surface);
      expect(kOnMaroon, Colors.white);
    });
  });

  group('palettes', () {
    test('dark palettes keep the original colors of every theme', () {
      for (final preset in AppThemePreset.values) {
        final dark = preset.palette(Brightness.dark);
        expect(dark.brightness, Brightness.dark);
        expect(dark.background, preset.background, reason: preset.label);
        expect(dark.primary, preset.primary, reason: preset.label);
        expect(dark.secondary, preset.secondary, reason: preset.label);
        expect(dark.surface, preset.surface, reason: preset.label);
        expect(dark.text, preset.text, reason: preset.label);
      }
    });

    test('every light palette is readable', () {
      for (final preset in AppThemePreset.values) {
        final light = preset.palette(Brightness.light);
        expect(light.brightness, Brightness.light);
        expect(light.background.computeLuminance(), greaterThan(0.8),
            reason: '${preset.label} light background');
        for (final ground in [
          light.background,
          light.surface,
          light.elevatedSurface
        ]) {
          for (final entry in {
            'text': light.text,
            'muted text': light.mutedText,
            'accent text': light.secondary,
            'small accent text': light.smallTextAccent,
            'success': light.success,
            'error': light.error,
            'info': light.info,
            'warm accent': light.warmAccent,
            'cool accent': light.coolAccent,
            'violet accent': light.violetAccent,
          }.entries) {
            expect(_contrast(entry.value, ground), greaterThanOrEqualTo(4.5),
                reason: '${preset.label} ${entry.key}');
          }
        }
        expect(_contrast(light.onPrimary, light.primary),
            greaterThanOrEqualTo(4.5),
            reason: '${preset.label} button text');
        expect(_contrast(light.onSecondary, light.secondary),
            greaterThanOrEqualTo(4.5),
            reason: '${preset.label} secondary button text');
        expect(_contrast(light.primary, light.surface),
            greaterThanOrEqualTo(3),
            reason: '${preset.label} primary on card');
      }
    });

    test('buildTheme makes a real light theme and stays dark by default', () {
      for (final preset in AppThemePreset.values) {
        expect(buildTheme(preset).brightness, Brightness.dark);
        final light = buildTheme(preset, Brightness.light);
        expect(light.brightness, Brightness.light, reason: preset.label);
        expect(light.colorScheme.brightness, Brightness.light);
        expect(light.scaffoldBackgroundColor,
            preset.lightPalette.background);
        expect(light.colorScheme.onPrimary, Colors.white);
        expect(light.appBarTheme.systemOverlayStyle?.statusBarIconBrightness,
            Brightness.dark);
        expect(
            buildTheme(preset)
                .appBarTheme
                .systemOverlayStyle
                ?.statusBarIconBrightness,
            Brightness.light);
      }
    });
  });

  group('screens', () {
    Widget app(Widget child) => ListenableBuilder(
          listenable: themeSettings,
          builder: (_, __) => MaterialApp(
            supportedLocales: const [Locale('en'), Locale('ar')],
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: buildTheme(themeSettings.selected, themeSettings.brightness),
            home: child,
          ),
        );

    testWidgets('Settings shows System, Light and Dark and saves the choice',
        (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(app(const Scaffold(body: SettingsScreen())));
      final picker = find.byKey(const ValueKey('appearance-mode'));
      await tester.scrollUntilVisible(picker, 300,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();

      expect(find.text('Light or dark'), findsOneWidget);
      expect(find.text('System'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text("Follows your phone's light or dark setting."),
          findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('appearance-light')));
      await tester.pumpAndSettle();
      expect(themeSettings.mode, AppearanceMode.light);
      expect(themeSettings.brightness, Brightness.light);
      expect(find.text('Always uses the light look.'), findsOneWidget);
      expect(
          (await SharedPreferences.getInstance())
              .getString('privilege_appearance_mode'),
          'light');

      await tester.tap(find.byKey(const ValueKey('appearance-dark')));
      await tester.pumpAndSettle();
      expect(themeSettings.mode, AppearanceMode.dark);
      expect(find.text('Always uses the dark look.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('appearance-system')));
      await tester.pumpAndSettle();
      expect(themeSettings.mode, AppearanceMode.system);
      expect(tester.takeException(), isNull);
    });

    for (final preset in AppThemePreset.values) {
      for (final mode in [AppearanceMode.light, AppearanceMode.dark]) {
        testWidgets(
            'login and logo build in ${preset.label} / ${mode.id}',
            (tester) async {
          tester.view.physicalSize = const Size(360, 640);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          themeSettings.selected = preset;
          themeSettings.mode = mode;
          await tester.pumpWidget(app(const LoginScreen()));
          await tester.pumpAndSettle();
          expect(find.byType(PrivilegeLogo), findsOneWidget);
          final image = tester.widget<Image>(find.descendant(
              of: find.byType(PrivilegeLogo), matching: find.byType(Image)));
          expect(
              (image.image as AssetImage).assetName,
              mode == AppearanceMode.dark
                  ? PrivilegeLogo.darkAsset
                  : PrivilegeLogo.lightAsset,
              reason: 'dark mode keeps the original logo');
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('intro screen uses the colors of the chosen mode',
        (tester) async {
      Color introBackground() => tester
          .widget<Scaffold>(find.descendant(
              of: find.byKey(const ValueKey('intro')),
              matching: find.byType(Scaffold)))
          .backgroundColor!;

      themeSettings.mode = AppearanceMode.dark;
      await tester.pumpWidget(PrivilegeApp(
        loginBuilder: (_) => const SizedBox(),
        homeBuilder: (_) => const SizedBox(),
      ));
      expect(introBackground(), AppThemePreset.privilege.background);

      await themeSettings.selectMode(AppearanceMode.light);
      await tester.pump();
      expect(introBackground(), AppThemePreset.privilege.lightPalette.background);
      expect(tester.takeException(), isNull);
    });

    testWidgets('System mode follows the phone when it switches',
        (tester) async {
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      themeSettings.mode = AppearanceMode.system;
      await tester.pumpWidget(PrivilegeApp(
        loginBuilder: (_) => const SizedBox(),
        homeBuilder: (_) => const SizedBox(),
      ));

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(themeSettings.brightness, Brightness.light);
      expect(Theme.of(tester.element(find.byKey(const ValueKey('intro')))).brightness,
          Brightness.light);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(themeSettings.brightness, Brightness.dark);
      expect(Theme.of(tester.element(find.byKey(const ValueKey('intro')))).brightness,
          Brightness.dark);
      expect(tester.takeException(), isNull);
    });
  });
}
