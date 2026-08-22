import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/providers.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../models/board_member.dart';
import '../../auth/auth_providers.dart';
import '../board_members_providers.dart';

const _roleLabels = {'owner': 'Dono', 'editor': 'Editor', 'viewer': 'Leitor'};

/// Pilha de avatares dos membros do board — clicar abre o diálogo de
/// gerenciamento (convidar, trocar papel, remover).
class BoardMembersButton extends ConsumerWidget {
  final String boardId;

  const BoardMembersButton({super.key, required this.boardId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final membersAsync = ref.watch(boardMembersProvider(boardId));

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => showDialog(context: context, builder: (_) => _MembersDialog(boardId: boardId)),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: membersAsync.when(
          data: (members) => SizedBox(
            height: 32,
            width: 32 + (members.length.clamp(0, 5) - 1).clamp(0, 4) * 22.0,
            child: Stack(
              children: [
                for (var i = 0; i < members.length.clamp(0, 4); i++)
                  Positioned(
                    left: i * 22.0,
                    child: _Avatar(name: members[i].user.name),
                  ),
                if (members.length > 4)
                  Positioned(
                    left: 4 * 22.0,
                    child: Container(
                      width: 32,
                      height: 32,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: TaskFlowColors.surfaceHover, shape: BoxShape.circle),
                      child: Text('+${members.length - 4}', style: const TextStyle(fontSize: 11)),
                    ),
                  ),
              ],
            ),
          ),
          loading: () => const SizedBox(width: 32, height: 32),
          error: (_, __) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String name;

  const _Avatar({required this.name});

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFDEDEDE),
        shape: BoxShape.circle,
        border: Border.all(color: TaskFlowColors.surfaceBackground, width: 2),
      ),
      child: Text(initial, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    );
  }
}

class _MembersDialog extends ConsumerStatefulWidget {
  final String boardId;

  const _MembersDialog({required this.boardId});

  @override
  ConsumerState<_MembersDialog> createState() => _MembersDialogState();
}

class _MembersDialogState extends ConsumerState<_MembersDialog> {
  final _emailController = TextEditingController();
  String _inviteRole = 'editor';
  String? _error;
  bool _inviting = false;

  Future<void> _invite() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    setState(() {
      _inviting = true;
      _error = null;
    });
    try {
      await ref.read(inviteRepositoryProvider).createInvite(widget.boardId, email: email, role: _inviteRole);
      _emailController.clear();
    } catch (e) {
      setState(() => _error = 'Não foi possível convidar. Confira o e-mail (precisa já ter conta no TaskFlow).');
    } finally {
      setState(() => _inviting = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(boardMembersProvider(widget.boardId));
    final currentUserId = ref.watch(authNotifierProvider).valueOrNull?.user.id;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Membros', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 12),
              membersAsync.when(
                data: (members) {
                  BoardMember? me;
                  for (final m in members) {
                    if (m.user.id == currentUserId) {
                      me = m;
                      break;
                    }
                  }
                  final isOwner = me?.role == 'owner';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 260),
                        child: ListView(
                          shrinkWrap: true,
                          children: members
                              .map((m) => _MemberRow(
                                    boardId: widget.boardId,
                                    member: m,
                                    canManage: isOwner && m.role != 'owner',
                                  ))
                              .toList(),
                        ),
                      ),
                      if (isOwner) ...[
                        const Divider(height: 24),
                        const Text('Convidar', style: TextStyle(fontSize: 13, color: TaskFlowColors.textSecondary)),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(hintText: 'E-mail de quem já tem conta no TaskFlow'),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            DropdownButton<String>(
                              value: _inviteRole,
                              items: const [
                                DropdownMenuItem(value: 'editor', child: Text('Editor')),
                                DropdownMenuItem(value: 'viewer', child: Text('Leitor')),
                              ],
                              onChanged: (v) => setState(() => _inviteRole = v ?? 'editor'),
                            ),
                            const Spacer(),
                            FilledButton(
                              onPressed: _inviting ? null : _invite,
                              style: FilledButton.styleFrom(backgroundColor: TaskFlowColors.btnPrimaryBg),
                              child: const Text('Convidar'),
                            ),
                          ],
                        ),
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(_error!, style: const TextStyle(color: TaskFlowColors.priorityUrgent, fontSize: 12)),
                          ),
                      ],
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Text('Erro: $e'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberRow extends ConsumerWidget {
  final String boardId;
  final BoardMember member;
  final bool canManage;

  const _MemberRow({required this.boardId, required this.member, required this.canManage});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          _Avatar(name: member.user.name),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.user.name, style: const TextStyle(fontSize: 14)),
                Text(member.user.email, style: const TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary)),
              ],
            ),
          ),
          if (canManage)
            DropdownButton<String>(
              value: member.role,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'editor', child: Text('Editor')),
                DropdownMenuItem(value: 'viewer', child: Text('Leitor')),
              ],
              onChanged: (role) async {
                if (role == null) return;
                await ref.read(boardMemberRepositoryProvider).updateRole(boardId, member.user.id, role: role);
                ref.invalidate(boardMembersProvider(boardId));
              },
            )
          else
            Text(_roleLabels[member.role] ?? member.role, style: const TextStyle(fontSize: 12, color: TaskFlowColors.textSecondary)),
          if (canManage)
            IconButton(
              icon: const Icon(Icons.close, size: 16),
              onPressed: () async {
                await ref.read(boardMemberRepositoryProvider).removeMember(boardId, member.user.id);
                ref.invalidate(boardMembersProvider(boardId));
              },
            ),
        ],
      ),
    );
  }
}
