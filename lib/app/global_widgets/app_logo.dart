import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config/app_config.dart';

/// Brand logo that automatically swaps between the light and dark artwork
/// based on the active [Theme] brightness.
///
/// Use [AppLogo.mark] for the compact square "SB" icon (splash, app bar) and
/// the default constructor for the full "StockBirch" wordmark (login, drawer).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 56})
      : _mark = false;

  /// Compact square mark — looks identical on light and dark backgrounds.
  const AppLogo.mark({super.key, this.height = 40}) : _mark = true;

  final double height;
  final bool _mark;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final asset = _mark
        ? AppConfig.logoMark
        : (isDark ? AppConfig.logoFullDark : AppConfig.logoFullLight);

    return SvgPicture.asset(
      asset,
      height: height,
      semanticsLabel: AppConfig.appName,
    );
  }
}
