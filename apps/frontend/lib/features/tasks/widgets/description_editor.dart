import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';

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
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          QuillSimpleToolbar(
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
          const Divider(height: 1),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120, maxHeight: 260),
            child: QuillEditor(
              controller: _controller,
              focusNode: _focusNode,
              scrollController: _scrollController,
              config: QuillEditorConfig(
                placeholder: l10n.descriptionPlaceholder,
                padding: const EdgeInsets.all(12),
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
