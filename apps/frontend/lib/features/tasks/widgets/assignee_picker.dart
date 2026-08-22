import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/taskflow_colors.dart';
import '../../boards/board_members_providers.dart';
import '../task_detail_providers.dart';

class AssigneePicker extends ConsumerWidget {
  final String boardId;
  final String taskId;
  final String? assigneeId;

  const AssigneePicker({super.key, required this.boardId, required this.taskId, required this.assigneeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(boardMembersProvider(boardId));

    return membersAsync.when(
      data: (members) => DropdownButton<String?>(
        value: assigneeId != null && members.any((m) => m.user.id == assigneeId) ? assigneeId : null,
        hint: const Text('Sem responsável', style: TextStyle(fontSize: 13, color: TaskFlowColors.textSecondary)),
        underline: Container(height: 1, color: TaskFlowColors.borderSubtle),
        items: [
          const DropdownMenuItem<String?>(value: null, child: Text('Sem responsável')),
          ...members.map((m) => DropdownMenuItem<String?>(value: m.user.id, child: Text(m.user.name))),
        ],
        onChanged: (userId) {
          ref.read(taskDetailNotifierProvider(taskId).notifier).setAssignee(userId);
        },
      ),
      loading: () => const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
