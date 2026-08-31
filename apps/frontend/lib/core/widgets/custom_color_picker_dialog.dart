import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart' hide colorToHex;

import '../config/l10n_extension.dart';
import '../utils/color_utils.dart';

/// Seletor de cor livre (roda HSV) — complementa a paleta fixa de swatches
/// (labels, subprojetos) para quem quer uma cor específica em vez de um dos
/// presets. Devolve o hex escolhido (`#RRGGBB`), ou `null` se cancelado.
Future<String?> showCustomColorPickerDialog(BuildContext context, {required String initialHex}) {
  var pickedColor = hexToColor(initialHex);
  final l10n = context.l10n;

  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.customColor),
      content: SingleChildScrollView(
        child: ColorPicker(
          pickerColor: pickedColor,
          onColorChanged: (color) => pickedColor = color,
          paletteType: PaletteType.hueWheel,
          enableAlpha: false,
          displayThumbColor: true,
          labelTypes: const [],
          hexInputBar: true,
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
        FilledButton(
          onPressed: () => Navigator.pop(context, colorToHex(pickedColor)),
          child: Text(l10n.useColor),
        ),
      ],
    ),
  );
}
