import 'package:flutter/material.dart';

/// Bonovela palette: brand purple, deep plum wordmark,
/// blush background).
class AppColors {
  static const Color primary = Color(0xFF903FD7); // brand purple
  static const Color primaryLight = Color(0xFFBB7FEF);
  static const Color plum = Color(0xFF3A1C54); // logo wordmark
  static const Color plumLight = Color(0xFF683B8F);

  static const Color background = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF7F5F8);
  static const Color blush = Color(0xFFF6EEFD); // header tint
  static const Color blushDeep = Color(0xFFEDDDFB);

  static const Color textPrimary = Color(0xFF1E1A22);
  static const Color textSecondary = Color(0xFF6E6A75);
  static const Color textHint = Color(0xFFA7A3AD);
  static const Color divider = Color(0xFFEFEDF1);

  static const Color tag = plumLight;
  static const Color star = Color(0xFFFF9F1C);
  static const Color gold = Color(0xFFFFB020);
  static const Color voucher = Color(0xFF7B5CFF);
  static const Color success = Color(0xFF2EB67D);
  static const Color error = Color(0xFFE5484D);

  /// Pill buttons (READ, TOP UP, Check in …).
  /// The Income purple (#B07FE8 → #7C3FD0): income cards, author tips, rejection notice and create buttons.
  static const LinearGradient incomeGradient = LinearGradient(colors: [Color(0xFFB07FE8), Color(0xFF7C3FD0)]);
  static const Color incomeTint = Color(0xFFF3ECFC);
  static const Color incomeText = Color(0xFF4B2A78);

  static const LinearGradient buttonGradient = LinearGradient(colors: [primaryLight, primary]);

  /// Soft blush wash behind the top of the tab screens.
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [blush, background],
  );

  /// Placeholder cover palettes, used until real cover art comes from the API.
  static const List<List<Color>> coverPalettes = [
    [Color(0xFF3A1C54), Color(0xFF903FD7)],
    [Color(0xFF1F1B3A), Color(0xFF6B4FA0)],
    [Color(0xFF240F36), Color(0xFF6D30A3)],
    [Color(0xFF0F2A3D), Color(0xFF3D7EA6)],
    [Color(0xFF2B1A0E), Color(0xFFB0723A)],
    [Color(0xFF14261C), Color(0xFF3F8A5E)],
    [Color(0xFF2A0F2E), Color(0xFF8A5BB4)],
    [Color(0xFF231F20), Color(0xFF8A7F86)],
  ];
}
