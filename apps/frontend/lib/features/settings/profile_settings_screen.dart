import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/taskflow_colors.dart';
import '../auth/auth_providers.dart';

class ProfileSettingsScreen extends ConsumerStatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  ConsumerState<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends ConsumerState<ProfileSettingsScreen> {
  final _nameController = TextEditingController();
  String? _loadedUserId;
  bool _saving = false;
  bool _saved = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _syncName(String userId, String name) {
    if (_loadedUserId == userId) return;
    _nameController.text = name;
    _loadedUserId = userId;
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _saving = true;
      _saved = false;
    });
    await ref.read(authNotifierProvider.notifier).updateName(name);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).valueOrNull?.user;
    if (user == null) return const SizedBox.shrink();
    _syncName(user.id, user.name);

    return Padding(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Perfil', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
            const SizedBox(height: 24),
            Text('E-mail', style: TextStyle(fontSize: 13, color: TaskFlowColors.textSecondary)),
            const SizedBox(height: 4),
            Text(user.email, style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 20),
            const Text('Nome de uso', style: TextStyle(fontSize: 13, color: TaskFlowColors.textSecondary)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Como você quer ser chamado'),
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: TaskFlowColors.btnPrimaryBg,
                    foregroundColor: TaskFlowColors.btnPrimaryText,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Salvar'),
                ),
                if (_saved) ...[
                  const SizedBox(width: 12),
                  const Text('Salvo.', style: TextStyle(color: TaskFlowColors.textSecondary)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
