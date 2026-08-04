import 'package:flutter/material.dart';

/// Tokens de cor — espelham DESIGN_SYSTEM.md §2
class TaskFlowColors {
  static const surfaceBackground = Color(0xFFFAFAFA);
  static const surfaceCard = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFF4F4F5);
  static const borderSubtle = Color(0xFFE4E4E7);
  static const surfaceHover = Color(0xFFEAEAEA);

  static const textPrimary = Color(0xFF18181B);
  static const textSecondary = Color(0xFF71717A);

  static const btnPrimaryBg = Color(0xFF27272A);
  static const btnPrimaryText = Color(0xFFFFFFFF);

  // Prioridade / prazo — uso exclusivo em indicadores, nunca em UI geral
  static const priorityLow = Color(0xFFA1A1AA);
  static const priorityNormal = Color(0xFF71717A);
  static const priorityHigh = Color(0xFFD97706);
  static const priorityUrgent = Color(0xFFDC2626);
}
