import 'package:flutter/material.dart';
import 'constants.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  void setTheme(String tema) {
    if (tema == 'Claro') {
      _themeMode = ThemeMode.light;
    } else if (tema == 'Oscuro') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: secondaryColor,
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      colorScheme: ColorScheme.fromSwatch(
        primarySwatch: const MaterialColor(
          0xFFC70039,
          <int, Color>{
            50: Color(0xFFFEE6EC),
            100: Color(0xFFFCCDD9),
            200: Color(0xFFFAA0B4),
            300: Color(0xFFF8738E),
            400: Color(0xFFF64569),
            500: Color(0xFFC70039),
            600: Color(0xFFAB0032),
            700: Color(0xFF8F002B),
            800: Color(0xFF730024),
            900: Color(0xFF57001D),
          },
        ),
        backgroundColor: secondaryColor,
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: Colors.grey[900],
      cardColor: Colors.grey[800],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.grey[850],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
        bodySmall: TextStyle(color: Colors.white60),
      ),
    );
  }
}
