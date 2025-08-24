import 'package:flutter/material.dart';

final MaterialColor primaryColor = Colors.indigo;

final ColorScheme colorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: primaryColor,
  onPrimary: Colors.white,
  secondary: primaryColor.shade50,
  tertiary: primaryColor.shade100,
  onSecondary: primaryColor.shade900,
  onTertiary: primaryColor.shade900,
  error: Colors.red.shade700,
  onError: Colors.white,
  surface: Colors.white,
  onSurface: Colors.black87,
);

final ThemeData appTheme = ThemeData(
  primarySwatch: primaryColor,
  visualDensity: VisualDensity.adaptivePlatformDensity,
  colorScheme: colorScheme,
  useMaterial3: true,
  appBarTheme: AppBarTheme(
    backgroundColor: primaryColor,
    titleTextStyle: TextStyle(color: Colors.white, fontSize: 18),
    actionsIconTheme: IconThemeData(color: Colors.white),
    iconTheme: IconThemeData(color: Colors.white),
  ),
);
