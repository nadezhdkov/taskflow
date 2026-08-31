import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';

/// Atalho estilo Notion: digitar `> ` no começo de uma linha vira uma
/// citação — o pacote já vem com atalhos prontos pra `**`/`__` (negrito),
/// `*` (itálico), `` ` `` (código), `~~` (riscado), `#`/`##`/`###`
/// (headings), `- ` (lista) e `1. ` (lista numerada), mas não tem um pra
/// citação por padrão.
final quoteShortcutEvent = SpaceShortcutEvent(
  character: '>',
  handler: (node, controller) => handleQuoteShortcut(controller),
);

bool handleQuoteShortcut(QuillController controller) {
  const phrase = '>';
  final selection = controller.selection;
  if (selection.baseOffset < phrase.length) return false;

  controller.replaceText(selection.baseOffset - phrase.length, phrase.length, '\n', null);
  final newOffset = selection.baseOffset - phrase.length;
  controller.updateSelection(
    TextSelection.collapsed(offset: newOffset),
    ChangeSource.local,
  );
  controller
    ..formatSelection(Attribute.blockQuote)
    ..replaceText(controller.selection.baseOffset + 1, 1, '', null);
  return true;
}
