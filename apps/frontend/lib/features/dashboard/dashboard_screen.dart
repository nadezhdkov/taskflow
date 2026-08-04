import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/providers.dart';
import '../../core/theme/taskflow_colors.dart';
import '../../core/widgets/app_shell.dart';
import 'dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _createBoard(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Novo projeto'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Nome do board')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Criar')),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    await ref.read(boardRepositoryProvider).createBoard(name: name.trim());
    ref.invalidate(boardsListProvider);
    ref.invalidate(boardsProgressProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(todayStatsProvider);
    final progressAsync = ref.watch(boardsProgressProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bom dia!', style: TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.5)),
          const SizedBox(height: 34),
          const Text('Hoje', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
          const SizedBox(height: 15),
          statsAsync.when(
            data: (stats) => Container(
              decoration: BoxDecoration(
                border: Border.all(color: TaskFlowColors.borderSubtle),
                borderRadius: BorderRadius.circular(16),
                color: TaskFlowColors.surfaceCard,
              ),
              child: Row(
                children: [
                  _StatTile(value: stats.total, label: 'tarefas'),
                  _StatTile(value: stats.completed, label: 'concluídas'),
                  _StatTile(value: stats.pending, label: 'pendentes', showDivider: false),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Erro: $e'),
          ),
          const SizedBox(height: 34),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Meus Projetos', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
              OutlinedButton(onPressed: () => _createBoard(context, ref), child: const Text('Novo projeto')),
            ],
          ),
          const SizedBox(height: 15),
          progressAsync.when(
            data: (boards) => Wrap(
              spacing: 14,
              runSpacing: 14,
              children: boards
                  .map((p) => SizedBox(
                        width: 260,
                        child: InkWell(
                          onTap: () => context.go('/boards/${p.board.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: TaskFlowColors.surfaceCard,
                              border: Border.all(color: TaskFlowColors.borderSubtle),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p.board.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text('${(p.ratio * 100).round()}% completo',
                                    style: const TextStyle(color: TaskFlowColors.textSecondary)),
                                const SizedBox(height: 18),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: p.ratio,
                                    minHeight: 5,
                                    backgroundColor: TaskFlowColors.borderSubtle,
                                    valueColor: const AlwaysStoppedAnimation(TaskFlowColors.textSecondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Erro: $e'),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final int value;
  final String label;
  final bool showDivider;

  const _StatTile({required this.value, required this.label, this.showDivider = true});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: showDivider
            ? const BoxDecoration(border: Border(right: BorderSide(color: TaskFlowColors.borderSubtle)))
            : null,
        child: Column(
          children: [
            Text('$value', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w400)),
            Text(label, style: const TextStyle(color: TaskFlowColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
