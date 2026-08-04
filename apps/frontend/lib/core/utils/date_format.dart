import 'package:intl/intl.dart';

/// Formato de data na UI: DD/MM/AAAA (locale pt-BR), conforme CLAUDE.md.
/// Nunca depender de input nativo (`<input type=date>` herda o locale do
/// navegador — divergência #4 documentada em PROJECT_SPEC_AND_ARCHITECTURE.md
/// §3.6): a Visão de tarefa usa sempre um DatePicker custom que passa por
/// este formatador.
class TaskFlowDateFormat {
  static final _display = DateFormat('dd/MM/yyyy', 'pt_BR');

  static String format(DateTime date) => _display.format(date);

  static String formatIso(String isoDate) => format(DateTime.parse(isoDate));

  static String toIso(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
