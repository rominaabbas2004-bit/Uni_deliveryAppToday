import 'package:flutter/material.dart';

class AppThemes {
  // 1. الثيم الفاتح (Light Mode)
  static final lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: const Color(0xFF2196F3),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black),
    ),
    // تعريف ألوان النصوص للوضع الفاتح
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.black),
    ),
  );

  // 2. الثيم الداكن (Dark Mode)
  static final darkTheme = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF5C94BD),
    scaffoldBackgroundColor: const Color(0xFF121212), // أسود مريح للعين
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF121212),
      elevation: 0,
    ),
    // تعريف ألوان النصوص للوضع الداكن
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Colors.white),
    ),
  );
}