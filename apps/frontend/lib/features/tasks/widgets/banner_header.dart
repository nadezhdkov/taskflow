import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';
import '../../../models/task.dart';
import '../task_detail_providers.dart';

const _contentTypeByExtension = {
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'webp': 'image/webp',
};

class BannerHeader extends ConsumerWidget {
  final Task task;

  const BannerHeader({super.key, required this.task});

  Future<void> _pickAndUpload(WidgetRef ref) async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    final file = result?.files.single;
    if (file == null || file.bytes == null) return;

    final extension = (file.extension ?? '').toLowerCase();
    final contentType = _contentTypeByExtension[extension];
    if (contentType == null) return;

    await ref
        .read(taskDetailNotifierProvider(task.id).notifier)
        .uploadBanner(file.bytes!, file.name, contentType);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (task.bannerImageUrl == null) {
      final colors = TaskFlowColors.of(context);
      return InkWell(
        onTap: () => _pickAndUpload(ref),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
            color: colors.surfaceSubtle,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Center(
            child: Text(context.l10n.addCover, style: TextStyle(color: colors.textSecondary)),
          ),
        ),
      );
    }

    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          child: Image.network(
            '${AppConfig.apiBaseUrl}${task.bannerImageUrl}',
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: Row(
            children: [
              _RoundIconButton(icon: Icons.image_outlined, onTap: () => _pickAndUpload(ref)),
              const SizedBox(width: 6),
              _RoundIconButton(
                icon: Icons.close,
                onTap: () => ref.read(taskDetailNotifierProvider(task.id).notifier).removeBanner(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _RoundIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(color: Colors.black45, shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }
}
