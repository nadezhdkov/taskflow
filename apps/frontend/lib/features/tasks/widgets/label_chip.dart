import 'package:flutter/material.dart';

import '../../../core/utils/color_utils.dart';
import '../../../models/label.dart';

/// Barra fina colorida — usada no topo do card do Kanban, antes do título.
class LabelStrip extends StatelessWidget {
  final TaskLabel label;

  const LabelStrip(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 8,
      decoration: BoxDecoration(color: hexToColor(label.color), borderRadius: BorderRadius.circular(4)),
    );
  }
}

/// Pill colorido com o nome — usado dentro do modal de tarefa.
class LabelPill extends StatelessWidget {
  final TaskLabel label;

  const LabelPill(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: hexToColor(label.color), borderRadius: BorderRadius.circular(6)),
      child: Text(label.name, style: const TextStyle(color: Colors.white, fontSize: 13)),
    );
  }
}
