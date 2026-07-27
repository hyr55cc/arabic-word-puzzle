import 'package:flutter/material.dart';

/// لوحة ألوان اللعبة (وضع فاتح وداكن).
abstract final class AppColors {
  // Brand.
  static const Color primary = Color(0xFF6C4DF4);
  static const Color secondary = Color(0xFF00C2A8);
  static const Color accent = Color(0xFFFFB547);

  // Light gradients.
  static const List<Color> lightBackground = <Color>[
    Color(0xFFEDE9FF),
    Color(0xFFE0F7F4),
    Color(0xFFFFF3E0),
  ];

  // Dark gradients.
  static const List<Color> darkBackground = <Color>[
    Color(0xFF191036),
    Color(0xFF0E2431),
    Color(0xFF241531),
  ];

  static const Color success = Color(0xFF2FBF71);
  static const Color error = Color(0xFFE85A71);
  static const Color star = Color(0xFFFFC93C);

  static const Color glassLight = Color(0xB3FFFFFF);
  static const Color glassDark = Color(0x33FFFFFF);

  static const List<Color> letterGradient = <Color>[
    Color(0xFF8B6DFF),
    Color(0xFF6C4DF4),
  ];
  static const List<Color> letterSelectedGradient = <Color>[
    Color(0xFFFFC93C),
    Color(0xFFFF9E2C),
  ];

  static const List<Color> confetti = <Color>[
    Color(0xFF6C4DF4),
    Color(0xFF00C2A8),
    Color(0xFFFFB547),
    Color(0xFFE85A71),
    Color(0xFF2FBF71),
    Color(0xFF4FC3F7),
  ];
}
