import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:taskflow_frontend/core/utils/date_format.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
  });

  test('formats date as DD/MM/AAAA', () {
    final date = DateTime(2026, 8, 15);
    expect(TaskFlowDateFormat.format(date), '15/08/2026');
  });

  test('formats ISO string as DD/MM/AAAA', () {
    expect(TaskFlowDateFormat.formatIso('2026-08-15'), '15/08/2026');
  });

  test('round-trips to ISO', () {
    final date = DateTime(2026, 1, 5);
    expect(TaskFlowDateFormat.toIso(date), '2026-01-05');
  });
}
