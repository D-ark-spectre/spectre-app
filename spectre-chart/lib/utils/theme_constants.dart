import 'package:flutter/material.dart';

class AppColors {
  static const electricBlue = Color(0xFF0A66C2);
  static const royalPurple = Color(0xFF7B2EDA);
  static const gold = Color(0xFFF5A623);
  static const emeraldGreen = Color(0xFF00D09C);
  static const rubyRed = Color(0xFFFF4B4B);
  static const carbonBlack = Color(0xFF1A1A2E);
  static const darkGrey = Color(0xFF2D2D3D);
  static const lightDark = Color(0xFF3A3A4A);
  static const silverWhite = Color(0xFFE8E8F0);
  static const greyText = Color(0xFF8A8A9A);

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlue, royalPurple],
  );
  
  static const goldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [gold, Color(0xFFFFD700)],
  );
  
  static const greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emeraldGreen, Color(0xFF00A86B)],
  );
  
  static const redGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [rubyRed, Color(0xFFC41E3A)],
  );
  
  static const darkCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [darkGrey, carbonBlack],
  );
}

class AppShadows {
  static const glowBlue = BoxShadow(
    color: Color(0x330A66C2),
    blurRadius: 20,
    spreadRadius: 2,
  );
  static const glowPurple = BoxShadow(
    color: Color(0x337B2EDA),
    blurRadius: 20,
    spreadRadius: 2,
  );
  static const glowGold = BoxShadow(
    color: Color(0x33F5A623),
    blurRadius: 15,
    spreadRadius: 1,
  );
  static const cardShadow = BoxShadow(
    color: Colors.black26,
    blurRadius: 10,
    offset: Offset(0, 4),
  );
}

class AppDurations {
  static const fast = Duration(milliseconds: 200);
  static const medium = Duration(milliseconds: 400);
  static const slow = Duration(milliseconds: 600);
}

class AppTextStyles {
  static const heading = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.silverWhite,
  );
  static const heading2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: AppColors.silverWhite,
  );
  static const heading3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.silverWhite,
  );
  static const body = TextStyle(fontSize: 14, color: AppColors.greyText);
  static const priceUp = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.emeraldGreen,
  );
  static const priceDown = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: AppColors.rubyRed,
  );
}