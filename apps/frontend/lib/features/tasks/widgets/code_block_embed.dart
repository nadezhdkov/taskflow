import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:flutter_highlight/themes/github.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';

/// Tipo do embed Quill usado por blocos de código com linguagem (` ```java `,
/// ` ```bash `, ...) — vira um bloco de verdade com highlight de sintaxe em
/// vez do atributo `code-block` simples (só monoespaçado, sem cor).
const codeEmbedType = 'code';

String encodeCodeBlock({required String language, required String code}) =>
    jsonEncode({'language': language, 'code': code});

({String language, String code}) decodeCodeBlock(String data) {
  final decoded = jsonDecode(data) as Map<String, dynamic>;
  final rawLanguage = decoded['language'] as String? ?? '';
  return (
    language: rawLanguage.isEmpty ? 'plaintext' : rawLanguage,
    code: decoded['code'] as String? ?? '',
  );
}

class CodeEmbedBuilder extends EmbedBuilder {
  const CodeEmbedBuilder();

  @override
  String get key => codeEmbedType;

  @override
  Widget build(BuildContext context, EmbedContext embedContext) {
    final decoded = decodeCodeBlock(embedContext.node.value.data as String);
    return _CodeBlockView(
      language: decoded.language,
      code: decoded.code,
      onEdit: embedContext.readOnly
          ? null
          : (language, code) => embedContext.controller.replaceText(
                embedContext.node.documentOffset,
                1,
                Embeddable(codeEmbedType, encodeCodeBlock(language: language, code: code)),
                null,
              ),
    );
  }
}

class _CodeBlockView extends StatelessWidget {
  final String language;
  final String code;
  final void Function(String language, String code)? onEdit;

  const _CodeBlockView({required this.language, required this.code, required this.onEdit});

  Future<void> _openEditDialog(BuildContext context) async {
    final l10n = context.l10n;
    final langController = TextEditingController(text: language);
    final codeController = TextEditingController(text: code);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editCodeBlock),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: langController,
                decoration: InputDecoration(labelText: l10n.codeLanguageLabel, hintText: 'java, python, bash...'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: codeController,
                maxLines: 14,
                minLines: 6,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.save)),
        ],
      ),
    );
    if (confirmed != true) return;
    final lang = langController.text.trim();
    onEdit?.call(lang.isEmpty ? 'plaintext' : lang, codeController.text);
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = isDark ? atomOneDarkTheme : githubTheme;
    final headerColor = theme['comment']?.color ?? colors.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: colors.borderSubtle)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                color: theme['root']?.backgroundColor ?? colors.surfaceSubtle,
                padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(language, style: TextStyle(fontSize: 12, color: headerColor)),
                    ),
                    if (onEdit != null)
                      Tooltip(
                        message: context.l10n.editCodeBlock,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _openEditDialog(context),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(Icons.edit_outlined, size: 14, color: headerColor),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: HighlightView(
                  code,
                  language: language,
                  theme: theme,
                  padding: const EdgeInsets.all(14),
                  textStyle: const TextStyle(fontFamily: 'monospace', fontSize: 13, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
