import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/config/l10n_extension.dart';
import '../../core/config/providers.dart';
import '../../core/theme/taskflow_colors.dart';
import '../../core/widgets/app_shell.dart';
import 'dashboard_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _createBoard(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.newProject),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: l10n.boardNameHint)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.create)),
        ],
      ),
    );
    if (name == null || name.trim().isEmpty) return;
    await ref.read(boardRepositoryProvider).createBoard(name: name.trim());
    ref.invalidate(boardsListProvider);
    ref.invalidate(boardsProgressProvider);
  }

  Future<void> _deleteBoard(BuildContext context, WidgetRef ref, String boardId, String boardName) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteProjectConfirmTitle),
        content: Text(l10n.deleteProjectConfirmBody(boardName)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: TaskFlowColors.priorityUrgent),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(boardRepositoryProvider).deleteBoard(boardId);
    ref.invalidate(boardsListProvider);
    ref.invalidate(boardsProgressProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(todayStatsProvider);
    final progressAsync = ref.watch(boardsProgressProvider);
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.goodMorning, style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w500, letterSpacing: -1.5)),
          const SizedBox(height: 34),
          Text(l10n.today, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
          const SizedBox(height: 15),
          statsAsync.when(
            data: (stats) => Container(
              decoration: BoxDecoration(
                border: Border.all(color: colors.borderSubtle),
                borderRadius: BorderRadius.circular(16),
                color: colors.surfaceCard,
              ),
              child: Row(
                children: [
                  _StatTile(value: stats.total, label: l10n.tasksLabel),
                  _StatTile(value: stats.completed, label: l10n.completedLabel),
                  _StatTile(value: stats.pending, label: l10n.pendingLabel, showDivider: false),
                ],
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.errorLabel(e.toString())),
          ),
          const SizedBox(height: 34),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.myProjects, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w500)),
              OutlinedButton(onPressed: () => _createBoard(context, ref), child: Text(l10n.newProject)),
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
                        child: Stack(
                          children: [
                            InkWell(
                              onTap: () => context.go('/boards/${p.board.id}'),
                              child: Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: colors.surfaceCard,
                                  border: Border.all(color: colors.borderSubtle),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(right: 24),
                                      child: Text(p.board.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(l10n.percentComplete((p.ratio * 100).round()),
                                        style: TextStyle(color: colors.textSecondary)),
                                    const SizedBox(height: 18),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(99),
                                      child: LinearProgressIndicator(
                                        value: p.ratio,
                                        minHeight: 5,
                                        backgroundColor: colors.borderSubtle,
                                        valueColor: AlwaysStoppedAnimation(colors.textSecondary),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: Tooltip(
                                message: l10n.deleteProjectTooltip,
                                child: IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  color: colors.textSecondary,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => _deleteBoard(context, ref, p.board.id, p.board.name),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ))
                  .toList(),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text(l10n.errorLabel(e.toString())),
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
    final colors = TaskFlowColors.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(25),
        decoration: showDivider ? BoxDecoration(border: Border(right: BorderSide(color: colors.borderSubtle))) : null,
        child: Column(
          children: [
            Text('$value', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w400)),
            Text(label, style: TextStyle(color: colors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
