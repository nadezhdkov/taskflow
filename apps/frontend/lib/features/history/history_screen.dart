import 'package:flutter/material.dart';

import '../../core/config/l10n_extension.dart';
import '../../core/theme/taskflow_colors.dart';

/// Stub visual: `activity_logs` é funcionalidade pós-v1.0 na spec
/// (PROJECT_SPEC_AND_ARCHITECTURE.md §1.5/§4.1). Sem repository/service/API
/// por trás — apenas mantém a navegação fiel ao protótipo.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.navHistory, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.5)),
          const SizedBox(height: 34),
          Text(l10n.recentActivity, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
          const SizedBox(height: 24),
          Text(l10n.comingSoon, style: TextStyle(color: TaskFlowColors.of(context).textSecondary)),
        ],
      ),
    );
  }
}
