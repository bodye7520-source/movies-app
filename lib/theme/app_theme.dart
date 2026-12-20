import 'package:flutter/material.dart';

/// All colors and text styles of the app live here, so widgets only read
/// them from `Theme.of(context)`.
abstract final class AppTheme {
  static const _seedColor = Color(0xFF6750A4);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: brightness,
        ),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontWeight: FontWeight.w700),
          titleMedium: TextStyle(fontWeight: FontWeight.bold),
          titleSmall: TextStyle(fontWeight: FontWeight.w600),
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
        inputDecorationTheme:
            const InputDecorationTheme(border: OutlineInputBorder()),
      );
}
