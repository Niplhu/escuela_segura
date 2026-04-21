import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

Widget buildInfoScreenBody({
  required BuildContext context,
  required ColorScheme colorScheme,
  required String infoUrl,
}) {
  return _WebInfoScreenBody(colorScheme: colorScheme, infoUrl: infoUrl);
}

class _WebInfoScreenBody extends StatefulWidget {
  const _WebInfoScreenBody({
    required this.colorScheme,
    required this.infoUrl,
  });

  final ColorScheme colorScheme;
  final String infoUrl;

  @override
  State<_WebInfoScreenBody> createState() => _WebInfoScreenBodyState();
}

class _WebInfoScreenBodyState extends State<_WebInfoScreenBody> {
  static const _backgroundAssetUrl = 'assets/assets/images/loading/fondo.avif';
  static const _logoAssetUrl = 'assets/assets/images/loading/logo.avif';

  late final String _viewType;
  late final web.HTMLDivElement _root;
  late final web.HTMLDivElement _loader;
  late final web.HTMLIFrameElement _iframe;
  late final JSFunction _onLoadJs;

  @override
  void initState() {
    super.initState();
    _viewType = 'escuela-segura-frame-${identityHashCode(this)}';
    _loader = _buildLoaderElement();
    _iframe = web.HTMLIFrameElement()
      ..src = widget.infoUrl
      ..style.border = '0'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.display = 'block'
      ..style.backgroundColor = '#FFFFFF'
      ..allowFullscreen = true;
    _root = web.HTMLDivElement()
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.position = 'relative'
      ..style.overflow = 'hidden'
      ..append(_iframe)
      ..append(_loader);

    _onLoadJs = ((web.Event _) {
      _loader.style.opacity = '0';
      _loader.style.pointerEvents = 'none';
    }).toJS;

    _iframe.addEventListener('load', _onLoadJs);
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return _root;
    });
  }

  @override
  void dispose() {
    _iframe.removeEventListener('load', _onLoadJs);
    super.dispose();
  }

  web.HTMLDivElement _buildLoaderElement() {
    final style = web.HTMLStyleElement()
      ..textContent = '''
        @keyframes escuelaSeguraBreathing {
          from { transform: scale(0.94); }
          to { transform: scale(1.06); }
        }
        @keyframes escuelaSeguraSpin {
          from { transform: rotate(0deg); }
          to { transform: rotate(360deg); }
        }
      ''';

    final overlay = web.HTMLDivElement()
      ..style.position = 'absolute'
      ..style.inset = '0'
      ..style.zIndex = '1'
      ..style.display = 'flex'
      ..style.alignItems = 'center'
      ..style.justifyContent = 'center'
      ..style.padding = '32px'
      ..style.boxSizing = 'border-box'
      ..style.backgroundColor = '#10243D'
      ..style.backgroundImage =
          'linear-gradient(rgba(0, 0, 0, 0.24), rgba(0, 0, 0, 0.24)), url("$_backgroundAssetUrl")'
      ..style.backgroundPosition = 'center'
      ..style.backgroundRepeat = 'no-repeat'
      ..style.backgroundSize = 'cover'
      ..style.transition = 'opacity 220ms ease';

    final content = web.HTMLDivElement()
      ..style.display = 'flex'
      ..style.flexDirection = 'column'
      ..style.alignItems = 'center'
      ..style.justifyContent = 'center'
      ..style.textAlign = 'center';

    final logo = web.HTMLImageElement()
      ..src = _logoAssetUrl
      ..style.width = '180px'
      ..style.maxWidth = '60vw'
      ..style.height = 'auto'
      ..style.animation =
          'escuelaSeguraBreathing 1.8s ease-in-out infinite alternate';

    final spinner = web.HTMLDivElement()
      ..style.width = '42px'
      ..style.height = '42px'
      ..style.marginTop = '24px'
      ..style.border = '3px solid rgba(255, 255, 255, 0.25)'
      ..style.borderTop = '3px solid #FFFFFF'
      ..style.borderRadius = '50%'
      ..style.animation = 'escuelaSeguraSpin 0.9s linear infinite';

    final text = web.HTMLDivElement()
      ..textContent = 'Cargando informacion...'
      ..style.marginTop = '18px'
      ..style.color = '#FFFFFF'
      ..style.fontSize = '16px'
      ..style.fontWeight = '600';

    content.append(logo);
    content.append(spinner);
    content.append(text);
    overlay.append(style);
    overlay.append(content);

    return overlay;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final compact = width < 720;

    return Container(
      color: widget.colorScheme.surface,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 16 : 20,
              vertical: compact ? 14 : 18,
            ),
            decoration: BoxDecoration(
              color: widget.colorScheme.primaryContainer,
              border: Border(
                bottom: BorderSide(color: widget.colorScheme.outlineVariant),
              ),
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: compact ? width - 48 : 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Explora la historia con acompanamiento',
                        style: TextStyle(
                          color: widget.colorScheme.onPrimaryContainer,
                          fontSize: compact ? 15 : 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Contenido recomendado para Chrome. Si no carga dentro de la app, abre el sitio directamente.',
                        style: TextStyle(
                          color: widget.colorScheme.onPrimaryContainer
                              .withValues(alpha: 0.88),
                          height: 1.35,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: widget.colorScheme.secondary,
                    foregroundColor: widget.colorScheme.onSecondary,
                    minimumSize: Size(compact ? double.infinity : 0, 48),
                  ),
                  onPressed: () => web.window.location.assign(widget.infoUrl),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('Abrir sitio'),
                ),
              ],
            ),
          ),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: widget.colorScheme.surface,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    widget.colorScheme.surface,
                    Colors.white,
                  ],
                ),
              ),
              child: HtmlElementView(viewType: _viewType),
            ),
          ),
        ],
      ),
    );
  }
}
