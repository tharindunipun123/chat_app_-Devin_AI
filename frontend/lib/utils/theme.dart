import 'package:flutter/material.dart';

class AppTheme {
  // WhatsApp-inspired colors
  static const Color primaryColor = Color(0xFF075E54);
  static const Color primaryDark = Color(0xFF054D44);
  static const Color accentColor = Color(0xFF25D366);
  static const Color chatBgColor = Color(0xFFECE5DD);
  static const Color senderBubbleColor = Color(0xFFDCF8C6);
  static const Color receiverBubbleColor = Color(0xFFFFFFFF);
  static const Color onlineColor = Color(0xFF25D366);
  static const Color offlineColor = Color(0xFF9E9E9E);
  static const Color unreadBadgeColor = Color(0xFF25D366);

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
        ),
      ),
    );
  }
}
