import 'package:flutter/material.dart';

import '../../core/config/l10n_extension.dart';

/// Fallback para plataformas sem `dart:html` (Android/desktop nativo) — o
/// Excalidraw self-hosted só é embutido via iframe na versão Web.
class DrawingCanvas extends StatelessWidget {
  const DrawingCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text(context.l10n.drawingsWebOnly));
  }
}
