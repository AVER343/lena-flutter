import 'package:flutter/material.dart';

class AppTypography {
  // Font Families
  static const String fontFamily = 'Inter';
  static const String headingFontFamily = 'Outfit';
  static const String monoFontFamily = 'RobotoMono';

  // Font Sizes
  static const double xs = 10.0;
  static const double sm = 12.0;
  static const double md = 14.0;
  static const double lg = 16.0;
  static const double xl = 18.0;
  static const double xxl = 24.0;
  static const double xxxl = 32.0;

  // Font Weights
  static const FontWeight regular = FontWeight.w400;
  static const FontWeight medium = FontWeight.w500;
  static const FontWeight semiBold = FontWeight.w600;
  static const FontWeight bold = FontWeight.w700;

  // Header Styles
  static const TextStyle h1 = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: xxxl,
    fontWeight: bold,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: xxl,
    fontWeight: semiBold,
    letterSpacing: -0.5,
    height: 1.3,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: headingFontFamily,
    fontSize: xl,
    fontWeight: semiBold,
    height: 1.4,
  );

  // Body Styles
  static const TextStyle bodyLg = TextStyle(
    fontFamily: fontFamily,
    fontSize: lg,
    fontWeight: regular,
    height: 1.5,
  );

  static const TextStyle bodyMd = TextStyle(
    fontFamily: fontFamily,
    fontSize: md,
    fontWeight: regular,
    height: 1.5,
  );

  static const TextStyle bodySm = TextStyle(
    fontFamily: fontFamily,
    fontSize: sm,
    fontWeight: regular,
    height: 1.5,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: xs,
    fontWeight: medium,
    letterSpacing: 0.5,
  );

  static const TextStyle mono = TextStyle(
    fontFamily: monoFontFamily,
    fontSize: sm,
    fontWeight: regular,
  );
}
