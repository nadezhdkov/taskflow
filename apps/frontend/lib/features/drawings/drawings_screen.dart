import 'package:flutter/material.dart';

import 'drawing_canvas.dart';

class DrawingsScreen extends StatelessWidget {
  const DrawingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(child: DrawingCanvas());
  }
}
