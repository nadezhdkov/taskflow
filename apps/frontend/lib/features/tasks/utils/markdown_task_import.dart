import 'dart:convert';

import '../widgets/code_block_embed.dart' show codeEmbedType, encodeCodeBlock;
import '../widgets/table_embed.dart' show encodeTableRows, tableEmbedType;

/// Item de checklist extraído de uma linha `- [ ]`/`- [x]` do markdown.
class ParsedChecklistItem {
  final String title;
  final bool done;

  ParsedChecklistItem(this.title, this.done);
}

/// Um grupo de itens de checklist — vira um `Checklist` próprio na tarefa.
/// O título vem do rótulo em negrito (`**Backend**`) ou heading que aparece
/// imediatamente antes do primeiro item do grupo.
class ParsedChecklist {
  final String title;
  final List<ParsedChecklistItem> items;

  ParsedChecklist(this.title, this.items);
}

class ParsedMarkdownTask {
  final String title;
  final String descriptionDeltaJson;
  final List<ParsedChecklist> checklists;

  ParsedMarkdownTask({
    required this.title,
    required this.descriptionDeltaJson,
    required this.checklists,
  });
}

final _checklistItemPattern = RegExp(r'^\s*[-*]\s*\[([ xX])\]\s+(.*)$');
final _boldOnlyLinePattern = RegExp(r'^\*\*(.+)\*\*$');
final _headingPattern = RegExp(r'^(#{1,6})\s+(.*)$');
final _bulletPattern = RegExp(r'^\s*[-*]\s+(.*)$');
final _tableDividerPattern = RegExp(r'^\|[\s|:-]+\|$');
final _inlineTokenPattern = RegExp(r'\*\*(.+?)\*\*|\*(.+?)\*|`(.+?)`');

/// Analisa um documento Markdown no formato usado pelo usuário (título `#`,
/// seções livres, checklist `- [ ]`/`- [x]` agrupada por rótulo em negrito)
/// e devolve título + descrição (como Delta JSON do Quill, com formatação
/// básica) + checklists prontos pra criar via API. Não é um parser CommonMark
/// completo — cobre só os padrões vistos no formato do usuário: headings
/// h1-h3, negrito/itálico/código inline, listas com marcador, blocos de
/// citações `>`, tabelas (embed de tabela, ver `table_embed.dart`) e blocos
/// de código com linguagem (` ```java `, ` ```bash `, ...), que viram um
/// embed com highlight de sintaxe de verdade (ver `code_block_embed.dart`).
ParsedMarkdownTask parseMarkdownTask(
  String markdown, {
  required String fallbackTitle,
  required String defaultChecklistTitle,
}) {
  final lines = markdown.replaceAll('\r\n', '\n').split('\n');

  String? title;
  final checklists = <ParsedChecklist>[];
  final descriptionOps = <Map<String, dynamic>>[];

  String? pendingLabel;
  ParsedChecklist? currentGroup;
  var inCodeBlock = false;
  String codeLanguage = 'plaintext';
  final codeBuffer = <String>[];

  void flushCodeBlock() {
    if (codeBuffer.isEmpty) return;
    descriptionOps.add({
      'insert': {codeEmbedType: encodeCodeBlock(language: codeLanguage, code: codeBuffer.join('\n'))},
    });
    codeBuffer.clear();
  }

  void closeChecklistGroup() => currentGroup = null;

  void emitBlock(String text, Map<String, dynamic>? blockAttrs) {
    for (final run in _inlineRuns(text)) {
      if (run.text.isEmpty) continue;
      descriptionOps.add({
        'insert': run.text,
        if (run.attrs != null) 'attributes': run.attrs,
      });
    }
    descriptionOps.add({
      'insert': '\n',
      if (blockAttrs != null && blockAttrs.isNotEmpty) 'attributes': blockAttrs,
    });
  }

  // Markdown trata linhas consecutivas sem separação em branco como um único
  // parágrafo "soft-wrapped" — sem isso, cada linha física do texto original
  // viraria um parágrafo Quill separado.
  final paragraphBuffer = <String>[];
  void flushParagraph() {
    if (paragraphBuffer.isEmpty) return;
    emitBlock(paragraphBuffer.join(' '), null);
    paragraphBuffer.clear();
  }

  // O editor de descrição não suporta tabela nativamente, mas registra um
  // embed próprio pra isso (ver `table_embed.dart`) — acumula a tabela
  // inteira e emite como um bloco real (grid com bordas), em vez de largar
  // as linhas `| a | b |` cruas como texto.
  final tableBuffer = <List<String>>[];
  void flushTable() {
    if (tableBuffer.isEmpty) return;
    descriptionOps.add({'insert': {tableEmbedType: encodeTableRows(List.of(tableBuffer))}});
    tableBuffer.clear();
  }

  void flushBlocks() {
    flushParagraph();
    flushTable();
  }

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    final trimmed = line.trim();

    if (trimmed.startsWith('```')) {
      if (inCodeBlock) {
        flushCodeBlock();
        inCodeBlock = false;
      } else {
        flushBlocks();
        closeChecklistGroup();
        final lang = trimmed.substring(3).trim();
        codeLanguage = lang.isEmpty ? 'plaintext' : lang;
        inCodeBlock = true;
      }
      continue;
    }
    if (inCodeBlock) {
      codeBuffer.add(line);
      continue;
    }

    // Título da tarefa: primeiro H1 do documento (não entra na descrição).
    if (title == null) {
      final h1 = _headingPattern.firstMatch(trimmed);
      if (h1 != null && h1.group(1)!.length == 1) {
        title = _plainText(h1.group(2)!.trim());
        continue;
      }
    }

    final checklistMatch = _checklistItemPattern.firstMatch(line);
    if (checklistMatch != null) {
      flushBlocks();
      final done = checklistMatch.group(1)!.toLowerCase() == 'x';
      final itemTitle = _plainText(checklistMatch.group(2)!.trim());
      currentGroup ??= _startGroup(checklists, pendingLabel ?? defaultChecklistTitle);
      pendingLabel = null;
      currentGroup!.items.add(ParsedChecklistItem(itemTitle, done));
      continue;
    }

    // Rótulo em negrito sozinho na linha, servindo de título pro próximo
    // grupo de checklist (ex.: "**Backend**" antes de vários "- [ ] ...").
    if (trimmed.isNotEmpty) {
      final boldOnly = _boldOnlyLinePattern.firstMatch(trimmed);
      if (boldOnly != null && _nextNonBlankIsChecklistItem(lines, i + 1)) {
        flushBlocks();
        pendingLabel = boldOnly.group(1)!.trim();
        closeChecklistGroup();
        continue;
      }
    }

    closeChecklistGroup();

    if (trimmed.isEmpty) {
      flushBlocks();
      continue;
    }

    if (_tableDividerPattern.hasMatch(trimmed)) continue;
    if (trimmed.startsWith('|') && trimmed.endsWith('|')) {
      flushParagraph();
      tableBuffer.add(_parseTableRow(trimmed));
      continue;
    }

    final heading = _headingPattern.firstMatch(trimmed);
    if (heading != null) {
      flushBlocks();
      emitBlock(heading.group(2)!.trim(), {'header': heading.group(1)!.length.clamp(1, 3)});
      continue;
    }

    if (trimmed.startsWith('> ') || trimmed == '>') {
      flushBlocks();
      emitBlock(trimmed.replaceFirst(RegExp(r'^>\s?'), ''), {'blockquote': true});
      continue;
    }

    final bullet = _bulletPattern.firstMatch(trimmed);
    if (bullet != null) {
      flushBlocks();
      emitBlock(bullet.group(1)!.trim(), {'list': 'bullet'});
      continue;
    }

    paragraphBuffer.add(trimmed);
  }
  flushBlocks();
  flushCodeBlock();

  return ParsedMarkdownTask(
    title: title ?? fallbackTitle,
    descriptionDeltaJson: jsonEncode(descriptionOps),
    checklists: checklists,
  );
}

ParsedChecklist _startGroup(List<ParsedChecklist> checklists, String title) {
  final group = ParsedChecklist(title, []);
  checklists.add(group);
  return group;
}

List<String> _parseTableRow(String trimmedLine) {
  final inner = trimmedLine.substring(1, trimmedLine.length - 1);
  return inner.split('|').map((cell) => _plainText(cell.trim())).toList();
}

bool _nextNonBlankIsChecklistItem(List<String> lines, int from) {
  for (var i = from; i < lines.length; i++) {
    final trimmed = lines[i].trim();
    if (trimmed.isEmpty) continue;
    return _checklistItemPattern.hasMatch(lines[i]);
  }
  return false;
}

class _Run {
  final String text;
  final Map<String, dynamic>? attrs;

  _Run(this.text, [this.attrs]);
}

List<_Run> _inlineRuns(String text) {
  final runs = <_Run>[];
  var last = 0;
  for (final match in _inlineTokenPattern.allMatches(text)) {
    if (match.start > last) {
      runs.add(_Run(text.substring(last, match.start)));
    }
    if (match.group(1) != null) {
      runs.add(_Run(match.group(1)!, {'bold': true}));
    } else if (match.group(2) != null) {
      runs.add(_Run(match.group(2)!, {'italic': true}));
    } else if (match.group(3) != null) {
      runs.add(_Run(match.group(3)!, {'code': true}));
    }
    last = match.end;
  }
  if (last < text.length) {
    runs.add(_Run(text.substring(last)));
  }
  if (runs.isEmpty) runs.add(_Run(text));
  return runs;
}

/// Texto sem marcadores inline — usado pro título da tarefa e dos itens de
/// checklist, que são campos de texto puro (sem formatação rica).
String _plainText(String text) => _inlineRuns(text).map((r) => r.text).join();
