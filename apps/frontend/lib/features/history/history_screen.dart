import 'package:flutter/material.dart';

import '../../core/theme/taskflow_colors.dart';

/// Stub visual: `activity_logs` é funcionalidade pós-v1.0 na spec
/// (PROJECT_SPEC_AND_ARCHITECTURE.md §1.5/§4.1). Sem repository/service/API
/// por trás — apenas mantém a navegação fiel ao protótipo.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Histórico', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.5)),
          const SizedBox(height: 34),
          const Text('Atividade recente', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
          const SizedBox(height: 24),
          const Text('Em breve.', style: TextStyle(color: TaskFlowColors.textSecondary)),
        ],
      ),
    );
  }
}
