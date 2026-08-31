import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/theme/taskflow_colors.dart';

/// Tipo do embed Quill pra linha divisória — Quill não tem um bloco de
/// "regra horizontal" nativo, então isso é um embed próprio, igual
/// tabela/código.
const dividerEmbedType = 'divider';

class DividerEmbedBuilder extends EmbedBuilder {
  const DividerEmbedBuilder();

  @override
  String get key => dividerEmbedType;

  @override
  Widget build(BuildContext context, EmbedContext embedContext) {
    final colors = TaskFlowColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1, thickness: 1, color: colors.borderSubtle),
    );
  }
}

/// Atalho estilo Notion: digitar `---` no começo de uma linha vazia vira uma
/// linha divisória.
final dividerShortcutEvent = CharacterShortcutEvent(
  key: 'Format triple hyphen to divider',
  character: '-',
  handler: _handleDividerShortcut,
);

bool _handleDividerShortcut(QuillController controller) {
  final selection = controller.selection;
  if (!selection.isCollapsed) return false;

  final plainText = controller.document.toPlainText();
  final cursor = selection.end;
  if (cursor < 3 || plainText.substring(cursor - 3, cursor) != '---') return false;
  // A linha só pode conter os três hifens até aqui — precisa começar no
  // início do documento ou logo depois de uma quebra de linha.
  if (cursor > 3 && plainText[cursor - 4] != '\n') return false;

  final hasNewlineRightAfter = cursor < plainText.length && plainText[cursor] == '\n';

  // Duas chamadas separadas (em vez de um único Delta manual) — é o mesmo
  // padrão seguro usado pelos atalhos nativos do pacote (ver
  // `_updateSelectionForKeyPhrase` em format_space_shortcut_event_handler.dart):
  // substitui os três hifens pelo embed, garante uma quebra de linha logo
  // depois (se ainda não houver uma) pra continuar digitando num parágrafo
  // novo.
  final embedOffset = cursor - 3;
  controller.replaceText(embedOffset, 3, Embeddable(dividerEmbedType, ''), null);
  final afterEmbedOffset = embedOffset + 1;
  if (!hasNewlineRightAfter) {
    controller.replaceText(afterEmbedOffset, 0, '\n', null);
  }
  controller.updateSelection(TextSelection.collapsed(offset: afterEmbedOffset + 1), ChangeSource.local);
  return true;
}
