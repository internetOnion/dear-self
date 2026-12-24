import 'package:flutter/material.dart';

/// Black text on white, with grey for hints and secondary text.
final ThemeData appTheme = ThemeData(
  colorScheme:
      ColorScheme.fromSeed(
        seedColor: Colors.black,
        dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
      ).copyWith(
        primary: Colors.black,
        onPrimary: Colors.white,
        surface: Colors.white,
        onSurface: Colors.black,
        // Cards, menus and dialogs.
        surfaceContainerLow: Colors.white,
        surfaceContainer: Colors.white,
        surfaceContainerHigh: Colors.white,
      ),
);
