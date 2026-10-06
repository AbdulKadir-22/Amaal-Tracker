abstract class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  /// Bottom padding required for scrollable views when the floating bottom nav bar is visible,
  /// accounting for nav bar height (76px), bottom margin (16px), safe area/system inset clearance,
  /// and comfortable content spacing so the last scrollable item clears the nav bar completely.
  static const double floatingNavBarContentPadding = 110.0;
}

