import 'package:flutter/material.dart';

class AppColors {
  static const secondary = Color(0xFF5C7CFA);

  static const background = Color(0xFFF4F7FE);

  static const border = Color(0xFFDDE4FF);
  static const pinggir = Color(0xFFC5CEF0); // warna pinggir button

  static const green = Color(0xFF2F9E44);
  static const orange = Color(0xFFF08C00);
  static const purple = Color(0xFF7048E8);

  //Gradient 1 - latar
  static const List<Color> cardGradient = [
    Color(0xFFEEF2FF),
    Color(0xFFE0E8FF),
    Color.fromARGB(255, 221, 231, 255),
  ];
  //Gradient 2 - box logo
  static const List<Color> boxGradient = [
    Color(0xFF3B5BDB),
    Color(0xFF4C6EF5),
  ];

  //Gradient 3 - button navigator
  static const List<Color> buttonGradient = [
    Color(0xFF3B5BDB),
    Color(0xFF5C7CFA),
  ];

  // Primary gradient colors
  static const Color primaryStart = Color(0xFF6C63FF);
  static const Color primaryEnd = Color(0xFF4A90D9);
  static const primary = Color(0xFF3B5BDB);

  // Background
  static const Color backgroundDark = Color(0xFF3D4BB5);
  static const Color backgroundLight = Color(0xFFF5F6FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color scaffoldBg = Color(0xFFF0F2FF);

  // Text
  static const Color textDark = Color(0xFF2D2D5A);
  static const Color textMedium = Color(0xFF6B7080);
  static const textLight = Color(0xFF6B7099);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textHint = Color(0xFFB0B7D3);

  // Input field
  static const Color inputBg = Color(0xFFFFFFFF);
  static const Color inputBorder = Color(0xFFE4E7F5);
  static const Color inputBorderFocused = Color(0xFF6C63FF);
  static const Color inputIcon = Color(0xFFADB3CC);

  // Button
  static const Color buttonPrimary = Color(0xFF5B6CF8);
  static const Color buttonGoogleBg = Color(0xFFFFFFFF);

  // OTP box
  static const Color otpBg = Color(0xFFFFFFFF);
  static const Color otpBorder = Color(0xFFE4E7F5);
  static const Color otpActive = Color(0xFF6C63FF);

  // Step indicator
  static const Color stepActive = Color(0xFF6C63FF);
  static const Color stepInactive = Color(0xFFD0D4F0);
  static const Color stepConnector = Color(0xFFE4E7F5);

  // Card / surface
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color cardShadow = Color(0x1A6C63FF);

  // Link / accent
  static const Color linkColor = Color(0xFF6C63FF);
  static const Color forgotPassword = Color(0xFF6C63FF);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3B5BDB), Color(0xFF4C6EF5)],
  );
  static const LinearGradient buttonGradient1 = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      Color(0xFF3B5BDB),
      Color(0xFF5C7CFA),
    ],
  );
  // Primary - Purple/Indigo sesuai UI

  static const Color primaryLight = Color(0xFFEEEDFF);
  static const Color primaryDark = Color(0xFF4A43CC);

  // Background

  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceColor = Color(0xFFF8F8FF);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);

  // RIASEC Dimension Colors
  static const Color colorR = Color(0xFF6C63FF); // Realistic
  static const Color colorI = Color(0xFF4ECDC4); // Investigative
  static const Color colorA = Color(0xFFFF6B6B); // Artistic
  static const Color colorS = Color(0xFF45B7D1); // Social
  static const Color colorE = Color(0xFFFFA07A); // Enterprising
  static const Color colorC = Color(0xFF98D8C8); // Conventional

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);

  // Progress bar
  static const Color progressActive = Color(0xFF6C63FF);
  static const Color progressInactive = Color(0xFFE5E7EB);

  // Selected state
  static const Color selectedBorder = Color(0xFF6C63FF);
  static const Color selectedBackground = Color(0xFFF0EFFF);
  static const Color unselectedBorder = Color(0xFFE5E7EB);

  // Likert scale
  static const Color likertSelected = Color(0xFF6C63FF);
  static const Color likertUnselected = Color(0xFFF3F4F6);

  // Divider
  static const Color divider = Color(0xFFF3F4F6);

  // Shadow
  static const Color shadow = Color(0x1A000000);
}
