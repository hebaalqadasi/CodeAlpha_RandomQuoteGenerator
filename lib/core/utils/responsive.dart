import 'dart:math' as math;

import 'package:flutter/material.dart';

class Responsive {
  final double width;
  final double height;

  const Responsive({required this.width, required this.height});

  factory Responsive.fromConstraints(BoxConstraints constraints) {
    return Responsive(
      width: constraints.maxWidth,
      height: constraints.maxHeight,
    );
  }

  // Device classification
  bool get isTablet => math.min(width, height) >= 600;

  bool get isLandscape => width > height;

  bool get isSmallPhone => width < 360;

  bool get isShortScreen => height < 650;

  // Splash logo
  double get splashLogoWidth {
    return math.min(math.min(width * 0.80, height * 0.78), 400.0);
  }

  // Home logo
  double get homeLogoWidth {
    return math.min(width, 520.0) * 0.75;
  }

  double get homeLogoHeight => height * 0.15;

  double get homeLogoTop => height * 0.025;

  // Moon illustration
  double get moonWidth {
    final maxWidth = isTablet ? 600.0 : 480.0;

    return math.min(math.min(width * 0.98, height * 0.48), maxWidth);
  }

  // Cloud illustration
  double get cloudsHeight {
    return math.min(width * 0.75, height * 0.42);
  }

  // Maximum content width
  double get contentMaxWidth => 520.0;
}
