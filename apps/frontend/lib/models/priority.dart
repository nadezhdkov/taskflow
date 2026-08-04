enum Priority {
  baixa,
  normal,
  alta,
  urgente;

  static Priority fromJson(String value) => Priority.values.firstWhere(
        (p) => p.name == value,
        orElse: () => Priority.normal,
      );

  String toJson() => name;

  String get label => switch (this) {
        Priority.baixa => 'Baixa',
        Priority.normal => 'Normal',
        Priority.alta => 'Alta',
        Priority.urgente => 'Urgente',
      };
}
