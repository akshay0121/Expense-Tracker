import 'package:flutter/material.dart';

extension SafeBottomPadding on BuildContext {
  /// Calculates adaptive bottom padding for sticky bottom widgets (e.g. fixed buttons).
  ///
  /// - Devices with large safe areas (e.g. iPhone with Home Indicator > 30) just use the safe area padding directly.
  /// - Devices with small safe areas (e.g. Android Gesture Nav ~16) get the safe area plus a little extra breathing room ([extraPadding]).
  /// - Devices with no safe area (e.g. Android 3-button Nav) fallback to [defaultPadding].
  double bottomNavPadding({
    double? defaultLegacyPadding,
    double? gestureNavExtraPadding,
  }) {
    final bottom = MediaQuery.paddingOf(this).bottom;

    if (Theme.of(this).platform == TargetPlatform.iOS) {
      // iPhones with Home Indicator
      return bottom;
    }

    if (bottom == 0) {
      // Legacy Android 3-button nav (no safe area reported)
      return defaultLegacyPadding ?? 30.0;
    } else if (bottom > 30) {
      // Modern Android 3-button edge-to-edge nav (reports ~48 safe area)
      return bottom +
          16.0; // Add breathing room so it doesn't sit flush against the solid buttons
    } else {
      // Android modern gesture nav (reports ~16-24 safe area)
      return bottom + (gestureNavExtraPadding ?? 12.0);
    }
  }
}
