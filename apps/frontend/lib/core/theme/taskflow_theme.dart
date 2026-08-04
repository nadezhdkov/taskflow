import 'package:flutter/material.dart';

import 'taskflow_colors.dart';
import 'taskflow_radius.dart';

final ThemeData taskFlowTheme = ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: TaskFlowColors.surfaceBackground,

  colorScheme: const ColorScheme.light(
    surface: TaskFlowColors.surfaceCard,
    onSurface: TaskFlowColors.textPrimary,
    primary: TaskFlowColors.btnPrimaryBg,
    onPrimary: TaskFlowColors.btnPrimaryText,
    outline: TaskFlowColors.borderSubtle,
    error: TaskFlowColors.priorityUrgent,
  ),

  // Escala tipográfica — DESIGN_SYSTEM.md §3
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      // h1 / display
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: TaskFlowColors.textPrimary,
    ),
    headlineSmall: TextStyle(
      // h2 / título de seção
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: TaskFlowColors.textPrimary,
    ),
    titleMedium: TextStyle(
      // h3 / título de coluna e card
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: TaskFlowColors.textPrimary,
    ),
    bodyMedium: TextStyle(
      // corpo de texto
      fontSize: 13,
      fontWeight: FontWeight.w400,
      height: 1.5,
      color: TaskFlowColors.textPrimary,
    ),
    labelSmall: TextStyle(
      // legendas, badges
      fontSize: 11,
      fontWeight: FontWeight.w400,
      color: TaskFlowColors.textSecondary,
    ),
  ),

  cardTheme: CardThemeData(
    color: TaskFlowColors.surfaceCard,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.md),
      side: const BorderSide(color: TaskFlowColors.borderSubtle, width: 1),
    ),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: TaskFlowColors.btnPrimaryBg,
      foregroundColor: TaskFlowColors.btnPrimaryText,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    ),
  ),

  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      backgroundColor: TaskFlowColors.surfaceSubtle,
      foregroundColor: TaskFlowColors.textPrimary,
      side: const BorderSide(color: TaskFlowColors.borderSubtle),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      ),
    ),
  ),

  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: TaskFlowColors.surfaceCard,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      borderSide: const BorderSide(color: TaskFlowColors.borderSubtle),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      borderSide: const BorderSide(color: TaskFlowColors.borderSubtle),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(TaskFlowRadius.sm),
      borderSide: const BorderSide(color: TaskFlowColors.btnPrimaryBg, width: 1.5),
    ),
  ),

  dividerTheme: const DividerThemeData(
    color: TaskFlowColors.borderSubtle,
    thickness: 1,
  ),
);
