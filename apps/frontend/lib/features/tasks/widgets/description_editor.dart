import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';
import 'code_block_embed.dart';
import 'divider_embed.dart';
import 'quote_shortcut.dart';
import 'table_embed.dart';

/// Editor de texto rico para a descrição da tarefa — guarda o conteúdo como
/// Delta JSON (flutter_quill). Salva com debounce a cada mudança, sem botão
/// "Salvar" explícito.
class DescriptionEditor extends StatefulWidget {
  final String? initialDeltaJson;
  final ValueChanged<String> onChanged;

  const DescriptionEditor({super.key, required this.initialDeltaJson, required this.onChanged});

  @override
  State<DescriptionEditor> createState() => _DescriptionEditorState();
}

class _DescriptionEditorState extends State<DescriptionEditor> {
  late final QuillController _controller;
  final _focusNode = FocusNode();
  final _scrollController = ScrollController();
  Timer? _debounce;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    Document document;
    try {
      final raw = widget.initialDeltaJson;
      document = raw == null || raw.isEmpty
          ? Document()
          : Document.fromJson(jsonDecode(raw) as List<dynamic>);
    } catch (_) {
      document = Document();
    }
    _controller = QuillController(
      document: document,
      selection: const TextSelection.collapsed(offset: 0),
    );
    _controller.document.changes.listen((_) => _scheduleSave());
  }

  void _scheduleSave() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () {
      widget.onChanged(jsonEncode(_controller.document.toDelta().toJson()));
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = TaskFlowColors.of(context);
    final l10n = context.l10n;
    // Os tamanhos de heading padrão do Quill (34/30/24px) são grandes demais
    // pra um editor de descrição compacto, e listas/citações não tinham
    // nenhum respiro horizontal entre a marcação e o texto — deixava tudo
    // colado e "ruim" de ler. Ajusta só esses pontos em cima do que o Quill
    // já calcula (fonte, cor, tema), sem reescrever o resto do estilo.
    final baseStyles = DefaultStyles.getInstance(context);
    final descriptionStyles = DefaultStyles(
      h1: baseStyles.h1?.copyWith(style: baseStyles.h1!.style.copyWith(fontSize: 24, height: 1.25)),
      h2: baseStyles.h2?.copyWith(style: baseStyles.h2!.style.copyWith(fontSize: 18, height: 1.3)),
      h3: baseStyles.h3?.copyWith(style: baseStyles.h3!.style.copyWith(fontSize: 15, height: 1.3)),
      lists: baseStyles.lists?.copyWith(horizontalSpacing: const HorizontalSpacing(4, 0)),
      quote: baseStyles.quote?.copyWith(horizontalSpacing: const HorizontalSpacing(16, 0)),
      indent: baseStyles.indent?.copyWith(horizontalSpacing: const HorizontalSpacing(16, 0)),
    );
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: QuillSimpleToolbar(
                  controller: _controller,
                  config: const QuillSimpleToolbarConfig(
                    showFontFamily: false,
                    showFontSize: false,
                    showSubscript: false,
                    showSuperscript: false,
                    showSearchButton: false,
                    showClipboardCopy: false,
                    showClipboardCut: false,
                    showClipboardPaste: false,
                    showAlignmentButtons: false,
                    showBackgroundColorButton: false,
                    showColorButton: false,
                    showCodeBlock: false,
                    showInlineCode: false,
                    showIndent: false,
                    showQuote: false,
                    showStrikeThrough: true,
                    showListCheck: false,
                    showDividers: false,
                  ),
                ),
              ),
              Tooltip(
                message: _expanded ? l10n.collapseDescription : l10n.expandDescription,
                child: IconButton(
                  icon: Icon(_expanded ? Icons.close_fullscreen : Icons.open_in_full, size: 16),
                  color: colors.textSecondary,
                  onPressed: () => setState(() => _expanded = !_expanded),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            constraints: BoxConstraints(minHeight: 120, maxHeight: _expanded ? 560 : 260),
            child: QuillEditor(
              controller: _controller,
              focusNode: _focusNode,
              scrollController: _scrollController,
              config: QuillEditorConfig(
                placeholder: l10n.descriptionPlaceholder,
                padding: const EdgeInsets.all(16),
                customStyles: descriptionStyles,
                embedBuilders: const [TableEmbedBuilder(), CodeEmbedBuilder(), DividerEmbedBuilder()],
                // Atalhos estilo Notion: `**`/`__` negrito, `*` itálico, `` ` ``
                // código, `~~` riscado e `#`/`##`/`###`/`- `/`1. ` (padrão do
                // pacote) + `> ` citação e `---` linha divisória (adicionados
                // aqui, ver quote_shortcut.dart/divider_embed.dart).
                characterShortcutEvents: [...standardCharactersShortcutEvents, dividerShortcutEvent],
                spaceShortcutEvents: [...standardSpaceShorcutEvents, quoteShortcutEvent],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Text(
              l10n.descriptionHint,
              style: TextStyle(fontSize: 11, color: colors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
