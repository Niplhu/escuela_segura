import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

Widget buildInfoScreenBody({
  required BuildContext context,
  required ColorScheme colorScheme,
  required String infoUrl,
}) {
  return _MobileInfoScreenBody(colorScheme: colorScheme, infoUrl: infoUrl);
}

class _MobileInfoScreenBody extends StatefulWidget {
  const _MobileInfoScreenBody({
    required this.colorScheme,
    required this.infoUrl,
  });

  final ColorScheme colorScheme;
  final String infoUrl;

  @override
  State<_MobileInfoScreenBody> createState() => _MobileInfoScreenBodyState();
}

class _MobileInfoScreenBodyState extends State<_MobileInfoScreenBody>
    with SingleTickerProviderStateMixin {
  static const _backgroundAsset = 'assets/images/loading/fondo.avif';
  static const _logoAsset = 'assets/images/loading/logo.avif';

  late final WebViewController _controller;
  bool _isLoading = true;
  late final AnimationController _breathingController;
  late final Animation<double> _breathingAnimation;

  @override
  void initState() {
    super.initState();
    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _breathingAnimation = Tween<double>(begin: 0.94, end: 1.06).animate(
      CurvedAnimation(
        parent: _breathingController,
        curve: Curves.easeInOut,
      ),
    );
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() => _isLoading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.infoUrl));
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final compact = width < 420;

    if (_isLoading) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_backgroundAsset, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.24),
            ),
          ),
          SafeArea(
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ScaleTransition(
                      scale: _breathingAnimation,
                      child: Image.asset(
                        _logoAsset,
                        width: compact ? 144 : 180,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Cargando informacion...',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 16 : 20,
            vertical: compact ? 14 : 16,
          ),
          decoration: BoxDecoration(
            color: widget.colorScheme.primaryContainer,
            border: Border(
              bottom: BorderSide(color: widget.colorScheme.outlineVariant),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explora la historia a tu ritmo',
                style: TextStyle(
                  color: widget.colorScheme.onPrimaryContainer,
                  fontSize: compact ? 15 : 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Cuando lo necesites, puedes abrir el formulario de denuncia sin salir de esta pantalla.',
                style: TextStyle(
                  color: widget.colorScheme.onPrimaryContainer.withValues(
                    alpha: 0.88,
                  ),
                  fontSize: 13,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        Expanded(child: WebViewWidget(controller: _controller)),
      ],
    );
  }
}
