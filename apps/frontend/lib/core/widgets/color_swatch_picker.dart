import 'package:flutter/material.dart';

import '../config/l10n_extension.dart';
import '../theme/taskflow_colors.dart';
import '../utils/color_utils.dart';
import 'custom_color_picker_dialog.dart';

/// Grid de swatches fixos (`presetLabelColors`) + um botão de "cor
/// personalizada" que abre a roda HSV — reaproveitado por labels e
/// subprojetos, os dois lugares com paleta livre no app.
class ColorSwatchPicker extends StatelessWidget {
  final String selectedColor;
  final ValueChanged<String> onChanged;

  const ColorSwatchPicker({super.key, required this.selectedColor, required this.onChanged});

  Future<void> _pickCustom(BuildContext context) async {
    final result = await showCustomColorPickerDialog(context, initialHex: selectedColor);
    if (result != null) onChanged(result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    final isCustom = !presetLabelColors.contains(selectedColor);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final hex in presetLabelColors)
          _Swatch(
            color: hexToColor(hex),
            selected: !isCustom && hex == selectedColor,
            onTap: () => onChanged(hex),
          ),
        Tooltip(
          message: context.l10n.customColor,
          child: InkWell(
            onTap: () => _pickCustom(context),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const SweepGradient(
                  colors: [Colors.red, Colors.yellow, Colors.green, Colors.cyan, Colors.blue, Colors.purple, Colors.red],
                ),
                borderRadius: BorderRadius.circular(8),
                border: isCustom ? Border.all(color: colors.textPrimary, width: 2) : null,
              ),
              child: Icon(
                isCustom ? Icons.check : Icons.add,
                color: Colors.white,
                size: 18,
                shadows: const [Shadow(color: Colors.black45, blurRadius: 3)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _Swatch({required this.color, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
          border: selected ? Border.all(color: TaskFlowColors.of(context).textPrimary, width: 2) : null,
        ),
        child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
      ),
    );
  }
}
