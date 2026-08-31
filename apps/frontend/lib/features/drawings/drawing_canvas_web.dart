import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/widgets/app_shell.dart';

/// Embute o Excalidraw self-hosted (container `excalidraw`, ver
/// docker-compose.yml) via iframe. O estado do desenho é salvo pelo próprio
/// Excalidraw no localStorage do navegador, escopado à origem do iframe —
/// não passa pelo backend do TaskFlow.
///
/// Um iframe é um elemento DOM real: nenhum widget Flutter empilhado por
/// cima dele bloqueia cliques (o Z-order do Flutter não existe para o
/// navegador). Por isso ouve `shellOverlayOpenProvider` e desliga
/// `pointer-events` no próprio elemento HTML sempre que o menu do shell
/// estiver aberto por cima — sem isso, dava pra "desenhar através" do menu.
class DrawingCanvas extends ConsumerStatefulWidget {
  const DrawingCanvas({super.key});

  @override
  ConsumerState<DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends ConsumerState<DrawingCanvas> {
  // Um viewType por instância evita colidir com uma registration anterior
  // (o factory não pode ser registrado duas vezes sob o mesmo nome) caso o
  // usuário saia e volte para /drawings mais de uma vez na mesma sessão.
  late final String _viewType = 'excalidraw-iframe-${identityHashCode(this)}';
  html.IFrameElement? _iframe;

  @override
  void initState() {
    super.initState();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = html.IFrameElement()
        ..src = AppConfig.excalidrawUrl
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%';
      _iframe = iframe;
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    final overlayOpen = ref.watch(shellOverlayOpenProvider);
    _iframe?.style.pointerEvents = overlayOpen ? 'none' : '';
    return HtmlElementView(viewType: _viewType);
  }
}
