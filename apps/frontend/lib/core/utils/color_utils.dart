import 'package:flutter/material.dart';

/// Paleta livre usada por labels e subprojetos — exceção explícita ao design
/// system monocromático, pedida pelo usuário. Sempre combinada com um botão
/// de cor personalizada (roda HSV, ver `custom_color_picker_dialog.dart`)
/// pra quem quiser uma cor fora desses presets.
const List<String> presetLabelColors = [
  '#4BCE97', '#94C748', '#F5CD47', '#FEA362', '#F87168',
  '#9F8FEF', '#579DFF', '#60C6D2', '#8590A2', '#E774BB',
  '#0FA173', '#5C8A00', '#946F00', '#C25100', '#C9372C',
  '#6E5DC6', '#0C66E4', '#1D7F8C', '#44546F', '#943D73',
];

/// Converte uma cor hex `#RRGGBB` (ou `#AARRGGBB`) em [Color]. Usado pelas
/// labels — a única área da UI com paleta livre, fora do design system
/// monocromático (pedido explícito do usuário).
Color hexToColor(String hex) {
  var value = hex.replaceFirst('#', '');
  if (value.length == 6) value = 'FF$value';
  return Color(int.parse(value, radix: 16));
}

/// Converte um [Color] de volta pra hex `#RRGGBB` (sem canal alfa) — usado
/// pelo seletor de cor livre, que trabalha com [Color] mas persiste hex.
String colorToHex(Color color) {
  final rgb = (color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0');
  return '#${rgb.toUpperCase()}';
}
