import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';

import '../../../core/config/l10n_extension.dart';
import '../../../core/theme/taskflow_colors.dart';

/// Tipo do embed Quill usado pra tabelas — o editor de descrição não tem
/// suporte nativo a tabela, então isso vira um bloco próprio no Delta
/// (`{"insert": {"table": "<json>"}}`) em vez de texto monoespaçado cru,
/// tanto pro import de Markdown quanto pra qualquer tabela digitada depois.
const tableEmbedType = 'table';

/// Linhas de tabela (primeira linha = cabeçalho) codificadas como o payload
/// de um embed — uma lista de listas de string em JSON.
String encodeTableRows(List<List<String>> rows) => jsonEncode(rows);

List<List<String>> decodeTableRows(String data) {
  final decoded = jsonDecode(data) as List;
  return decoded.map((row) => (row as List).map((cell) => cell.toString()).toList()).toList();
}

/// Serializa de volta pro formato pipe-delimitado (`| a | b |`) — usado só
/// pelo diálogo de edição, que trata a tabela como texto cru em vez de um
/// grid de campos, mais simples de implementar e de editar de uma vez.
String tableRowsToText(List<List<String>> rows) => rows.map((r) => '| ${r.join(' | ')} |').join('\n');

List<List<String>> parseTableText(String text) {
  return text
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .map((line) {
        var inner = line;
        if (inner.startsWith('|')) inner = inner.substring(1);
        if (inner.endsWith('|')) inner = inner.substring(0, inner.length - 1);
        return inner.split('|').map((c) => c.trim()).toList();
      })
      .toList();
}

class TableEmbedBuilder extends EmbedBuilder {
  const TableEmbedBuilder();

  @override
  String get key => tableEmbedType;

  @override
  Widget build(BuildContext context, EmbedContext embedContext) {
    final rows = decodeTableRows(embedContext.node.value.data as String);
    return _TableEmbedView(
      rows: rows,
      onEdit: embedContext.readOnly
          ? null
          : (newRows) => embedContext.controller.replaceText(
                embedContext.node.documentOffset,
                1,
                Embeddable(tableEmbedType, encodeTableRows(newRows)),
                null,
              ),
    );
  }
}

class _TableEmbedView extends StatelessWidget {
  final List<List<String>> rows;
  final ValueChanged<List<List<String>>>? onEdit;

  const _TableEmbedView({required this.rows, required this.onEdit});

  Future<void> _openEditDialog(BuildContext context) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: tableRowsToText(rows));
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.editTable),
        content: SizedBox(
          width: 480,
          child: TextField(
            controller: controller,
            maxLines: 12,
            minLines: 4,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            decoration: InputDecoration(hintText: l10n.editTableHint),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: Text(l10n.save)),
        ],
      ),
    );
    if (result == null) return;
    final newRows = parseTableText(result);
    if (newRows.isEmpty) return;
    onEdit?.call(newRows);
  }

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final colors = TaskFlowColors.of(context);
    final columnCount = rows.map((r) => r.length).reduce((a, b) => a > b ? a : b);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              decoration: BoxDecoration(border: Border.all(color: colors.borderSubtle)),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: const IntrinsicColumnWidth(),
                  border: TableBorder(
                    horizontalInside: BorderSide(color: colors.borderSubtle),
                    verticalInside: BorderSide(color: colors.borderSubtle),
                  ),
                  children: [
                    for (var r = 0; r < rows.length; r++)
                      TableRow(
                        decoration: r == 0 ? BoxDecoration(color: colors.surfaceHover) : null,
                        children: [
                          for (var c = 0; c < columnCount; c++)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                              child: Text(
                                c < rows[r].length ? rows[r][c] : '',
                                style: TextStyle(
                                  fontWeight: r == 0 ? FontWeight.w600 : FontWeight.normal,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (onEdit != null)
            Positioned(
              top: 4,
              right: 4,
              child: Tooltip(
                message: context.l10n.editTable,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _openEditDialog(context),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: colors.surfaceCard, shape: BoxShape.circle),
                    child: Icon(Icons.edit_outlined, size: 14, color: colors.textSecondary),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
