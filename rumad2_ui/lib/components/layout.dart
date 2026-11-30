/// Shared spacing and sizes, so pages and components stay consistent.
abstract final class Spacing {
  static const xs = 4.0;
  static const sm = 12.0;
  static const md = 16.0;
}

/// Screen widths where layouts change.
abstract final class Breakpoint {
  /// Tables switch to cards below this.
  static const sm = 640.0;

  /// Navigation switches from the bottom bar to the side rail here.
  static const md = 768.0;
  static const lg = 1000.0;
}

abstract final class ContentWidth {
  /// Page content cap on wide windows, so forms and buttons don't stretch
  /// edge to edge (the Solid app's `max-w-2xl`).
  static const page = 672.0;
}
