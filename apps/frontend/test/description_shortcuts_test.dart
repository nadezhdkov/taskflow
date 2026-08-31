import 'package:flutter/widgets.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_frontend/features/tasks/widgets/divider_embed.dart';
import 'package:taskflow_frontend/features/tasks/widgets/quote_shortcut.dart';

QuillController _controllerWithText(String text) {
  final controller = QuillController.basic();
  controller.replaceText(0, 0, text, TextSelection.collapsed(offset: text.length));
  return controller;
}

void main() {
  group('quoteShortcutEvent', () {
    test('turns "> " at the start of a line into a blockquote', () {
      final controller = _controllerWithText('>');
      final handled = handleQuoteShortcut(controller);

      expect(handled, isTrue);
      final delta = controller.document.toDelta();
      final quoteOp = delta.toList().firstWhere((op) => op.data == '\n');
      expect(quoteOp.attributes?['blockquote'], isTrue);
    });

    test('does nothing when there is no leading ">"', () {
      final controller = QuillController.basic();
      final handled = handleQuoteShortcut(controller);
      expect(handled, isFalse);
    });
  });

  group('dividerShortcutEvent', () {
    test('turns "---" at the start of an empty line into a divider embed', () {
      final controller = _controllerWithText('---');
      final handled = dividerShortcutEvent.execute(controller);

      expect(handled, isTrue);
      final ops = controller.document.toDelta().toList();
      final embedOp = ops.firstWhere((op) => op.data is Map);
      expect((embedOp.data as Map).containsKey(dividerEmbedType), isTrue);
    });

    test('does not trigger for fewer than three hyphens', () {
      final controller = _controllerWithText('--');
      final handled = dividerShortcutEvent.execute(controller);
      expect(handled, isFalse);
    });

    test('does not trigger when the hyphens are not at the start of the line', () {
      final controller = _controllerWithText('abc---');
      final handled = dividerShortcutEvent.execute(controller);
      expect(handled, isFalse);
    });

    test('does not trigger mid-word (e.g. typing inside a longer dash run)', () {
      final controller = _controllerWithText('----');
      final handled = dividerShortcutEvent.execute(controller);
      // The last 3 chars are still "---", preceded by another "-" (not a
      // newline/start of doc) — must not fire.
      expect(handled, isFalse);
    });
  });
}
