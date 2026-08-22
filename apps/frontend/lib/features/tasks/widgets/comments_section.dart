import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/taskflow_colors.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../models/comment.dart';
import '../../auth/auth_providers.dart';
import '../task_detail_providers.dart';

class CommentsSection extends ConsumerStatefulWidget {
  final String taskId;
  final List<TaskComment> comments;

  const CommentsSection({super.key, required this.taskId, required this.comments});

  @override
  ConsumerState<CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends ConsumerState<CommentsSection> {
  final _newCommentController = TextEditingController();

  Future<void> _submit() async {
    final body = _newCommentController.text.trim();
    if (body.isEmpty) return;
    _newCommentController.clear();
    await ref.read(taskDetailNotifierProvider(widget.taskId).notifier).addComment(body);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Comentários e atividade', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: AppIcon('avatar', size: 28),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _newCommentController,
                minLines: 1,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Escrever um comentário...',
                  suffixIcon: IconButton(icon: const Icon(Icons.send, size: 18), onPressed: _submit),
                ),
                onSubmitted: (_) => _submit(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...widget.comments.reversed.map((c) => _CommentTile(taskId: widget.taskId, comment: c)),
      ],
    );
  }
}

class _CommentTile extends ConsumerStatefulWidget {
  final String taskId;
  final TaskComment comment;

  const _CommentTile({required this.taskId, required this.comment});

  @override
  ConsumerState<_CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends ConsumerState<_CommentTile> {
  bool _editing = false;
  late final _controller = TextEditingController(text: widget.comment.body);

  Future<void> _save() async {
    final body = _controller.text.trim();
    if (body.isEmpty) return;
    setState(() => _editing = false);
    await ref
        .read(taskDetailNotifierProvider(widget.taskId).notifier)
        .editComment(widget.comment.id, body);
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = ref.watch(authNotifierProvider).valueOrNull?.user.id;
    final isAuthor = widget.comment.author.id == currentUserId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(top: 4), child: AppIcon('avatar', size: 28)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(widget.comment.author.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                    const SizedBox(width: 8),
                    Text(
                      widget.comment.createdAt.substring(0, 16).replaceFirst('T', ' '),
                      style: const TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary),
                    ),
                    if (widget.comment.isEdited) ...[
                      const SizedBox(width: 6),
                      const Text('(editado)', style: TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary)),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                if (_editing) ...[
                  TextField(controller: _controller, maxLines: 4, autofocus: true),
                  Row(
                    children: [
                      TextButton(onPressed: _save, child: const Text('Salvar')),
                      TextButton(
                        onPressed: () => setState(() => _editing = false),
                        child: const Text('Cancelar'),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(widget.comment.body),
                  if (isAuthor)
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => setState(() => _editing = true),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                          child: const Text('Editar', style: TextStyle(fontSize: 12)),
                        ),
                        const SizedBox(width: 12),
                        TextButton(
                          onPressed: () => ref
                              .read(taskDetailNotifierProvider(widget.taskId).notifier)
                              .deleteComment(widget.comment.id),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 0)),
                          child: const Text('Excluir', style: TextStyle(fontSize: 12)),
                        ),
                      ],
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
