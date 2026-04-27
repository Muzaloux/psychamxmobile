import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const primaryGreen = Color(0xFF2E7D32);
  static const softGreen = Color(0xFFA8D5BA);
  static const mintGreenExact = Color(0xFFDFF0E3);
  static const lightCream = Color(0xFFF7F8F4);
  static const warmYellowExact = Color(0xFFFFF3CD);
  static const sageGreen = Color(0xFF7FA68C);
  static const deepGreenText = Color(0xFF1E2A22);
  static const mutedGray = Color(0xFF6B7280);
  static const crisisRed = Color(0xFFD66A5C);

  static const softCream = lightCream;
  static const porcelain = lightCream;
  static const paleMint = mintGreenExact;
  static const mistGreen = softGreen;
  static const sage = sageGreen;
  static const freshGreen = primaryGreen;
  static const deepGreen = primaryGreen;
  static const ink = deepGreenText;
  static const charcoal = deepGreenText;
  static const muted = mutedGray;
  static const warmLine = Color(0xFFE0E9DD);
  static const softYellow = warmYellowExact;

  static const forestBlack = deepGreenText;
  static const nightForest = deepGreenText;
  static const deepMoss = primaryGreen;
  static const cardForest = lightCream;
  static const moss = sageGreen;
  static const lime = primaryGreen;
  static const cream = lightCream;
  static const clayRed = crisisRed;

  static const brightMint = primaryGreen;
  static const aquaMint = softGreen;
  static const calmCyan = mintGreenExact;
  static const teal = primaryGreen;
  static const deepTeal = deepGreenText;
  static const navy = deepGreenText;
  static const stabilityBlue = deepGreenText;
  static const deepBlue = deepGreenText;
  static const serenityGreen = mintGreenExact;
  static const mintGreen = mintGreenExact;
  static const optimismYellow = warmYellowExact;
  static const warmYellow = warmYellowExact;
  static const primary = primaryGreen;
  static const secondary = softGreen;
  static const electricGreen = primaryGreen;
  static const olive = sageGreen;
  static const mist = mintGreenExact;
  static const warmGrey = lightCream;
  static const darkBackground = lightCream;
  static const cardBackground = lightCream;
  static const panel = Color(0xFFF2F8EA);
  static const surface = lightCream;
  static const textDark = deepGreenText;
  static const textLight = deepGreenText;
  static const textMuted = mutedGray;
  static const line = warmLine;

  static const appGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      lightCream,
      mintGreenExact,
      lightCream,
      softGreen,
    ],
    stops: [0, 0.44, 0.76, 1],
  );

  static const panelGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [lightCream, mintGreenExact, softGreen],
  );

  static const calmGlowGradient = RadialGradient(
    colors: [Color(0xCCFFFFFF), softGreen, Colors.transparent],
    stops: [0, 0.45, 1],
  );
}
