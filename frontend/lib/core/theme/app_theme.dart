import 'package:flutter/material.dart';

import '../../shared/widgets/pulsey_ui.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: PulseyColors.backgroundTop,
      colorScheme: ColorScheme.fromSeed(
        seedColor: PulseyColors.heart,
        brightness: Brightness.light,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: PulseyColors.heart.withValues(alpha: 0.14),
        labelTextStyle: const WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w700, color: PulseyColors.white),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: PulseyColors.heart);
          }
          return const IconThemeData(color: PulseyColors.muted);
        }),
      ),
    );
  }
}
