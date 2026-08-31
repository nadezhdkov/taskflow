import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_frontend/features/tasks/utils/markdown_task_import.dart';
import 'package:taskflow_frontend/features/tasks/widgets/code_block_embed.dart';
import 'package:taskflow_frontend/features/tasks/widgets/table_embed.dart';

const _sampleMarkdown = '''
# Fase 4 — Banco de Preços

> **Catálogo:** E1, E2, E3 · **Depende de:** — · **Estimativa:** 1 semana
> **Desbloqueia:** Fase 6 (Cotação de Preços)

## Objetivo

Registrar referências externas de preço (licitações de terceiros, Diário
Oficial) e os preços praticados por item em cada uma, para servir de base
de consulta na Cotação de Preços do Processo.

## Escopo

- CRUD de **Fonte de Preço** com upload do arquivo comprobatório
- Cadastro de **preços por item** dentro de cada Fonte

## Tasks

**Backend**
- [x] 4.1 Migrations `fontes_preco` e `fonte_preco_itens` (+ `Auditavel`)
- [ ] 4.2 Models `FontePreco`, `FontePrecoItem` + relação `Item::precos()`

**Frontend**
- [ ] 4.7 `views/ente/FontesPrecoListView.vue` — lista com filtros

## Critérios de aceite

1. Um ADMINISTRADOR/OPERADOR do Ente cadastra uma Fonte de Preço.
''';

void main() {
  group('parseMarkdownTask', () {
    test('extracts the first H1 as the title', () {
      final result = parseMarkdownTask(
        _sampleMarkdown,
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      expect(result.title, 'Fase 4 — Banco de Preços');
    });

    test('falls back to the given title when there is no H1', () {
      final result = parseMarkdownTask(
        'Just some text, no heading at all.',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      expect(result.title, 'Sem título');
    });

    test('groups checklist items under the preceding bold label', () {
      final result = parseMarkdownTask(
        _sampleMarkdown,
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      expect(result.checklists, hasLength(2));
      expect(result.checklists[0].title, 'Backend');
      expect(result.checklists[0].items, hasLength(2));
      expect(result.checklists[1].title, 'Frontend');
      expect(result.checklists[1].items, hasLength(1));
    });

    test('preserves the done/not-done state of checklist items', () {
      final result = parseMarkdownTask(
        _sampleMarkdown,
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final backend = result.checklists[0];
      expect(backend.items[0].done, isTrue);
      expect(backend.items[0].title, contains('Migrations'));
      expect(backend.items[1].done, isFalse);
    });

    test('strips inline markdown from checklist item titles', () {
      final result = parseMarkdownTask(
        _sampleMarkdown,
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final title = result.checklists[0].items[0].title;
      expect(title, isNot(contains('`')));
    });

    test('items without a preceding bold label fall into the default checklist', () {
      final result = parseMarkdownTask(
        '# T\n\n- [ ] solo item\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      expect(result.checklists, hasLength(1));
      expect(result.checklists[0].title, 'Checklist');
      expect(result.checklists[0].items.single.title, 'solo item');
    });

    test('converts headings, bold/italic runs, and bullet lists into Quill delta ops', () {
      final result = parseMarkdownTask(
        '# T\n\n## Objetivo\n\nTexto com **negrito** e *itálico*.\n\n- item um\n- item dois\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final ops = jsonDecode(result.descriptionDeltaJson) as List;

      final headingOp = ops.firstWhere(
        (op) => op['insert'] == '\n' && (op['attributes']?['header']) == 2,
      );
      expect(headingOp, isNotNull);

      final boldOp = ops.firstWhere((op) => op['insert'] == 'negrito');
      expect(boldOp['attributes']['bold'], isTrue);

      final italicOp = ops.firstWhere((op) => op['insert'] == 'itálico');
      expect(italicOp['attributes']['italic'], isTrue);

      final bulletOps = ops.where(
        (op) => op['insert'] == '\n' && (op['attributes']?['list']) == 'bullet',
      );
      expect(bulletOps, hasLength(2));
    });

    test('turns a markdown table into a table embed, skipping the divider row', () {
      final result = parseMarkdownTask(
        '# T\n\n| Coluna | Tipo |\n|---|---|\n| id | uuid |\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final ops = jsonDecode(result.descriptionDeltaJson) as List;
      final tableOp = ops.firstWhere((op) => op['insert'] is Map && (op['insert'] as Map).containsKey('table'));
      final rows = decodeTableRows((tableOp['insert'] as Map)['table'] as String);

      expect(rows, [
        ['Coluna', 'Tipo'],
        ['id', 'uuid'],
      ]);
    });

    test('strips inline markdown from table cells', () {
      final result = parseMarkdownTask(
        '# T\n\n'
        '| Coluna | Tipo | Nota |\n'
        '|---|---|---|\n'
        '| `user_id` | FK users, cascade | destinatário |\n'
        '| `tipo` | string | ex.: `x` |\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final ops = jsonDecode(result.descriptionDeltaJson) as List;
      final tableOp = ops.firstWhere((op) => op['insert'] is Map && (op['insert'] as Map).containsKey('table'));
      final rows = decodeTableRows((tableOp['insert'] as Map)['table'] as String);

      expect(rows, hasLength(3));
      expect(rows[1][0], 'user_id');
      expect(rows.expand((r) => r).any((cell) => cell.contains('`')), isFalse);
    });

    test('turns a fenced code block with a language tag into a code embed', () {
      final result = parseMarkdownTask(
        '# T\n\n```java\nSystem.out.println("hi");\nint x = 1;\n```\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final ops = jsonDecode(result.descriptionDeltaJson) as List;
      final codeOp = ops.firstWhere((op) => op['insert'] is Map && (op['insert'] as Map).containsKey('code'));
      final decoded = decodeCodeBlock((codeOp['insert'] as Map)['code'] as String);

      expect(decoded.language, 'java');
      expect(decoded.code, 'System.out.println("hi");\nint x = 1;');
    });

    test('defaults a fenced code block with no language tag to plaintext', () {
      final result = parseMarkdownTask(
        '# T\n\n```\njust text\n```\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final ops = jsonDecode(result.descriptionDeltaJson) as List;
      final codeOp = ops.firstWhere((op) => op['insert'] is Map && (op['insert'] as Map).containsKey('code'));
      final decoded = decodeCodeBlock((codeOp['insert'] as Map)['code'] as String);

      expect(decoded.language, 'plaintext');
      expect(decoded.code, 'just text');
    });

    test('does not apply inline markdown parsing inside code blocks', () {
      final result = parseMarkdownTask(
        '# T\n\n```bash\necho "**not bold**"\n```\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final ops = jsonDecode(result.descriptionDeltaJson) as List;
      final codeOp = ops.firstWhere((op) => op['insert'] is Map && (op['insert'] as Map).containsKey('code'));
      final decoded = decodeCodeBlock((codeOp['insert'] as Map)['code'] as String);

      expect(decoded.code, 'echo "**not bold**"');
    });

    test('merges soft-wrapped paragraph lines into a single block', () {
      final result = parseMarkdownTask(
        '# T\n\nLinha um\nLinha dois\nLinha três\n\n## Próxima\n',
        fallbackTitle: 'Sem título',
        defaultChecklistTitle: 'Checklist',
      );
      final ops = jsonDecode(result.descriptionDeltaJson) as List;
      final merged = ops.firstWhere((op) => (op['insert'] as String).startsWith('Linha um'));
      expect(merged['insert'], 'Linha um Linha dois Linha três');
    });
  });
}
