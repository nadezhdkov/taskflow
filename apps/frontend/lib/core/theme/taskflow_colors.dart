import 'package:flutter/material.dart';

/// Tokens de cor neutros — espelham DESIGN_SYSTEM.md §2. Viraram campos de
/// instância (via `ThemeExtension`) em vez de `static const` pra poder mudar
/// em tempo de execução com o tema claro/escuro — ver `TaskFlowColors.of`.
class TaskFlowColors extends ThemeExtension<TaskFlowColors> {
  final Color surfaceBackground;
  final Color surfaceCard;
  final Color surfaceSubtle;
  final Color borderSubtle;
  final Color surfaceHover;
  final Color textPrimary;
  final Color textSecondary;
  final Color btnPrimaryBg;
  final Color btnPrimaryText;

  const TaskFlowColors({
    required this.surfaceBackground,
    required this.surfaceCard,
    required this.surfaceSubtle,
    required this.borderSubtle,
    required this.surfaceHover,
    required this.textPrimary,
    required this.textSecondary,
    required this.btnPrimaryBg,
    required this.btnPrimaryText,
  });

  static const light = TaskFlowColors(
    surfaceBackground: Color(0xFFFAFAFA),
    surfaceCard: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFF4F4F5),
    borderSubtle: Color(0xFFE4E4E7),
    surfaceHover: Color(0xFFEAEAEA),
    textPrimary: Color(0xFF18181B),
    textSecondary: Color(0xFF71717A),
    btnPrimaryBg: Color(0xFF27272A),
    btnPrimaryText: Color(0xFFFFFFFF),
  );

  static const dark = TaskFlowColors(
    surfaceBackground: Color(0xFF18181B),
    surfaceCard: Color(0xFF202023),
    surfaceSubtle: Color(0xFF232326),
    borderSubtle: Color(0xFF3F3F46),
    surfaceHover: Color(0xFF303033),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    btnPrimaryBg: Color(0xFFFAFAFA),
    btnPrimaryText: Color(0xFF18181B),
  );

  static TaskFlowColors of(BuildContext context) =>
      Theme.of(context).extension<TaskFlowColors>() ?? light;

  // Cores de prioridade/prazo são tokens semânticos fixos — não variam entre
  // claro/escuro (uso exclusivo em indicadores, nunca em UI geral).
  static const priorityLow = Color(0xFFA1A1AA);
  static const priorityNormal = Color(0xFF71717A);
  static const priorityHigh = Color(0xFFD97706);
  static const priorityUrgent = Color(0xFFDC2626);

  @override
  TaskFlowColors copyWith({
    Color? surfaceBackground,
    Color? surfaceCard,
    Color? surfaceSubtle,
    Color? borderSubtle,
    Color? surfaceHover,
    Color? textPrimary,
    Color? textSecondary,
    Color? btnPrimaryBg,
    Color? btnPrimaryText,
  }) {
    return TaskFlowColors(
      surfaceBackground: surfaceBackground ?? this.surfaceBackground,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      surfaceHover: surfaceHover ?? this.surfaceHover,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      btnPrimaryBg: btnPrimaryBg ?? this.btnPrimaryBg,
      btnPrimaryText: btnPrimaryText ?? this.btnPrimaryText,
    );
  }

  @override
  TaskFlowColors lerp(ThemeExtension<TaskFlowColors>? other, double t) {
    if (other is! TaskFlowColors) return this;
    return TaskFlowColors(
      surfaceBackground: Color.lerp(surfaceBackground, other.surfaceBackground, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      surfaceHover: Color.lerp(surfaceHover, other.surfaceHover, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      btnPrimaryBg: Color.lerp(btnPrimaryBg, other.btnPrimaryBg, t)!,
      btnPrimaryText: Color.lerp(btnPrimaryText, other.btnPrimaryText, t)!,
    );
  }
}
