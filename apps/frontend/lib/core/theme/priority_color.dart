import 'package:flutter/material.dart';

import 'taskflow_colors.dart';

/// Helper de mapeamento prioridade → cor, para uso em indicadores de card
/// (bolinha de prioridade, badge de "Atrasada" etc — DESIGN_SYSTEM.md §2.3)
Color priorityColor(String priority) {
  switch (priority) {
    case 'baixa':
      return TaskFlowColors.priorityLow;
    case 'alta':
      return TaskFlowColors.priorityHigh;
    case 'urgente':
      return TaskFlowColors.priorityUrgent;
    case 'normal':
    default:
      return TaskFlowColors.priorityNormal;
  }
}
