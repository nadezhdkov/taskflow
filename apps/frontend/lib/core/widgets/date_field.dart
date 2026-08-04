import 'package:flutter/material.dart';

import '../utils/date_format.dart';

/// Campo de data que sempre exibe/edita em DD/MM/AAAA via showDatePicker
/// (nunca um `<input type=date>`/TextField com parsing manual do locale do
/// navegador — corrige divergência #4 de PROJECT_SPEC_AND_ARCHITECTURE.md §3.6).
class DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  const DateField({super.key, required this.label, required this.value, required this.onChanged});

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      child: InputDecorator(
        decoration: InputDecoration(labelText: label),
        child: Text(value == null ? 'Selecionar data' : TaskFlowDateFormat.format(value!)),
      ),
    );
  }
}
