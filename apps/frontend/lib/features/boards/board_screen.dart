import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/taskflow_colors.dart';
import 'board_providers.dart';
import 'widgets/add_column_slot.dart';
import 'widgets/board_members_panel.dart';
import 'widgets/kanban_column.dart';

class BoardScreen extends ConsumerWidget {
  final String boardId;

  const BoardScreen({super.key, required this.boardId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final boardAsync = ref.watch(boardProvider(boardId));

    return boardAsync.when(
      data: (state) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(state.board.name, style: const TextStyle(fontSize: 29)),
                        if (state.board.description != null)
                          Text(state.board.description!, style: const TextStyle(color: TaskFlowColors.textSecondary)),
                      ],
                    ),
                  ),
                  BoardMembersButton(boardId: boardId),
                ],
              ),
            ),
            const SizedBox(height: 25),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...state.columns.map((c) => Padding(
                          padding: const EdgeInsets.only(right: 15),
                          child: KanbanColumn(
                            boardId: boardId,
                            column: c,
                            tasks: state.tasksFor(c.id),
                            allColumns: state.columns,
                          ),
                        )),
                    AddColumnSlot(boardId: boardId),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Erro ao carregar board: $e')),
    );
  }
}
