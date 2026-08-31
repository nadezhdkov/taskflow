import 'package:flutter/material.dart';

import '../../../core/theme/taskflow_colors.dart';

/// Checkbox circular usado para marcar/desmarcar uma tarefa como concluída —
/// substitui os antigos indicadores de prioridade/status, que não fazem
/// sentido para um app de uso pessoal.
class CompletionCheckbox extends StatelessWidget {
  final bool completed;
  final VoidCallback onTap;
  final double size;

  const CompletionCheckbox({super.key, required this.completed, required this.onTap, this.size = 22});

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: completed ? colors.textPrimary : Colors.transparent,
          border: Border.all(
            color: completed ? colors.textPrimary : const Color(0xFF9A9AA0),
            width: 1.6,
          ),
        ),
        child: completed ? Icon(Icons.check, size: size * 0.65, color: Colors.white) : null,
      ),
    );
  }
}
