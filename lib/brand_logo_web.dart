import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

const _logoAssetUrl = 'assets/assets/images/loading/logo.avif';

Widget buildBrandLogo({
  required double size,
  BoxFit fit = BoxFit.contain,
  bool invert = false,
  Widget? fallback,
}) {
  return _WebBrandLogo(
    size: size,
    fit: fit,
    invert: invert,
    fallback: fallback,
  );
}

class _WebBrandLogo extends StatefulWidget {
  const _WebBrandLogo({
    required this.size,
    required this.fit,
    required this.invert,
    required this.fallback,
  });

  final double size;
  final BoxFit fit;
  final bool invert;
  final Widget? fallback;

  @override
  State<_WebBrandLogo> createState() => _WebBrandLogoState();
}

class _WebBrandLogoState extends State<_WebBrandLogo> {
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _viewType = 'escuela-segura-logo-${identityHashCode(this)}';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return web.HTMLImageElement()
        ..src = _logoAssetUrl
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = _toObjectFit(widget.fit)
        ..style.filter = widget.invert ? 'brightness(0) saturate(100%)' : 'none'
        ..style.display = 'block';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: HtmlElementView(viewType: _viewType),
    );
  }

  String _toObjectFit(BoxFit fit) {
    switch (fit) {
      case BoxFit.fill:
        return 'fill';
      case BoxFit.contain:
        return 'contain';
      case BoxFit.cover:
        return 'cover';
      case BoxFit.fitWidth:
        return 'contain';
      case BoxFit.fitHeight:
        return 'contain';
      case BoxFit.none:
        return 'none';
      case BoxFit.scaleDown:
        return 'scale-down';
    }
  }
}
