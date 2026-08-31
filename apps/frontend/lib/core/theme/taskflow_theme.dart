import 'package:flutter/material.dart';

import 'taskflow_colors.dart';
import 'taskflow_radius.dart';

ThemeData _buildTheme(TaskFlowColors colors, Brightness brightness) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: colors.surfaceBackground,
    extensions: [colors],

    colorScheme: ColorScheme(
      brightness: brightness,
      surface: colors.surfaceCard,
      onSurface: colors.textPrimary,
      primary: colors.btnPrimaryBg,
      onPrimary: colors.btnPrimaryText,
      secondary: colors.btnPrimaryBg,
      onSecondary: colors.btnPrimaryText,
      outline: colors.borderSubtle,
      error: TaskFlowColors.priorityUrgent,
      onError: colors.btnPrimaryText,
    ),

    // Escala tipográfica — DESIGN_SYSTEM.md §3
    textTheme: TextTheme(
      displayLarge: TextStyle(
        // h1 / display
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: colors.textPrimary,
      ),
      headlineSmall: TextStyle(
        // h2 / título de seção
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        // h3 / título de coluna e card
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        // corpo de texto
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: colors.textPrimary,
      ),
      labelSmall: TextStyle(
        // legendas, badges
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
    ),

    cardTheme: CardThemeData(
      color: colors.surfaceCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.md),
        side: BorderSide(color: colors.borderSubtle, width: 1),
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.btnPrimaryBg,
        foregroundColor: colors.btnPrimaryText,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: colors.surfaceSubtle,
        foregroundColor: colors.textPrimary,
        side: BorderSide(color: colors.borderSubtle),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.surfaceCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
        borderSide: BorderSide(color: colors.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
        borderSide: BorderSide(color: colors.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
        borderSide: BorderSide(color: colors.btnPrimaryBg, width: 1.5),
      ),
    ),

    dividerTheme: DividerThemeData(
      color: colors.borderSubtle,
      thickness: 1,
    ),
  );
}

final ThemeData taskFlowTheme = _buildTheme(TaskFlowColors.light, Brightness.light);
final ThemeData taskFlowDarkTheme = _buildTheme(TaskFlowColors.dark, Brightness.dark);
