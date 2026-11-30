import 'package:material_ui/material_ui.dart';

/// The Solid app's emerald primary, per brightness.
const _accentLight = Color(0xFF00792B);
const _accentDark = Color(0xFF50C878);

/// How much accent the selected-tab fill gets over its gray.
const _indicatorTint = 0.2;

/// How much lighter that gray is in dark mode, so it stands off the background.
const _darkIndicatorLift = 0.15;

/// White, or dark gray in dark mode, with emerald for primary actions and
/// highlights.
ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final accent = dark ? _accentDark : _accentLight;
  final ink = dark ? Colors.white : Colors.black;
  final paper = dark ? Colors.black : Colors.white;

  // Grays for everything, then the accent swapped in for primary only.
  final gray = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
  );
  // The default variant, whose containers contrast with the accent (a
  // switch's thumb sits on the accent when hovered).
  final green = ColorScheme.fromSeed(seedColor: accent, brightness: brightness);

  // The selected tab's fill: gray with a hint of the accent.
  final indicatorGray = dark
      ? Color.lerp(gray.secondaryContainer, ink, _darkIndicatorLift)!
      : gray.secondaryContainer;
  final indicator = Color.lerp(indicatorGray, accent, _indicatorTint);

  return ThemeData(
    useMaterial3: true,
    navigationRailTheme: NavigationRailThemeData(indicatorColor: indicator),
    navigationBarTheme: NavigationBarThemeData(indicatorColor: indicator),
    colorScheme: gray.copyWith(
      primary: accent,
      onPrimary: paper,
      primaryContainer: green.primaryContainer,
      onPrimaryContainer: green.onPrimaryContainer,
      inversePrimary: green.inversePrimary,
      // Tonal buttons' fill: a lighter gray than the default, so their text
      // stands out more.
      secondaryContainer: gray.surfaceContainerHighest,
      surfaceTint: accent,
      // Dark mode keeps the scheme's own dark gray rather than pure black.
      surface: dark ? gray.surface : paper,
      onSurface: ink,
    ),
  );
}
