import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_frontend/core/theme/priority_color.dart';
import 'package:taskflow_frontend/core/theme/taskflow_colors.dart';

void main() {
  test('priorityColor maps every level to the documented token', () {
    expect(priorityColor('baixa'), TaskFlowColors.priorityLow);
    expect(priorityColor('normal'), TaskFlowColors.priorityNormal);
    expect(priorityColor('alta'), TaskFlowColors.priorityHigh);
    expect(priorityColor('urgente'), TaskFlowColors.priorityUrgent);
  });

  test('unknown priority falls back to normal', () {
    expect(priorityColor('unknown'), TaskFlowColors.priorityNormal);
  });
}
