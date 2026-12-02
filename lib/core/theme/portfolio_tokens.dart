import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Editorial media asset paths for Uthaya Kiri's portfolio.
class PortfolioMedia {
  static const String heroPortrait = 'assets/images/uthai_hero.jpg';
}

/// Strict Black, Burgundy & White portfolio color palette.
class PortfolioColors {
  static const Color heroPaper = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFF5F3F4);
  static const Color avatarCard = Color(0xFFFFFFFF);
  static const Color awardsCard = Color(0xFF6D001A);
  static const Color darkCard = Color(0xFF000000);
  static const Color ink = Color(0xFF000000);
  static const Color pureBlack = Color(0xFF000000);
  static const Color burgundy = Color(0xFF6D001A);
  static const Color burgundyAccent = Color(0xFFB8324F);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color statementGrey = Color(0xFF7A686D);
  static const Color white = Color(0xFFFFFFFF);
}

/// Responsive scaling metrics anchored on 1440px desktop / 390px mobile.
class PortfolioScale {
  static const double desktopArtboardWidth = 1440.0;
  static const double mobileArtboardWidth = 390.0;
  static const double mobileBreakpoint = 760.0;
  static const double tabletBreakpoint = 1024.0;

  static bool isMobile(double viewportWidth) =>
      viewportWidth <= mobileBreakpoint;

  /// True for phones and tablets that use the docked bottom navigation bar.
  static bool isCompactNav(double viewportWidth) =>
      viewportWidth <= tabletBreakpoint;

  static double unitFor(double viewportWidth) {
    if (isMobile(viewportWidth)) {
      return viewportWidth / mobileArtboardWidth;
    }
    return math.min(viewportWidth / desktopArtboardWidth, 1.333);
  }
}

/// Variable typography helpers for InterTight and Archivo.
class PortfolioType {
  static TextStyle interTight({
    required double size,
    double weight = 500,
    Color color = PortfolioColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'InterTight',
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontVariations: [FontVariation('wght', weight)],
    );
  }

  static TextStyle archivo({
    required double size,
    double weight = 640,
    double width = 104,
    Color color = PortfolioColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: 'Archivo',
      fontSize: size,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontVariations: [
        FontVariation('wdth', width),
        FontVariation('wght', weight),
      ],
    );
  }
}
