import 'package:flutter/material.dart';

/// Converte uma cor hex `#RRGGBB` (ou `#AARRGGBB`) em [Color]. Usado pelas
/// labels — a única área da UI com paleta livre, fora do design system
/// monocromático (pedido explícito do usuário).
Color hexToColor(String hex) {
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  return Color(int.parse(value, radix: 16));
}
