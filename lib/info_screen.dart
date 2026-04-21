import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';

import 'brand_logo.dart';
import 'info_screen_body.dart' as info_screen_body;
import 'report_draft.dart';
import 'report_panel.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  static const infoUrl = 'https://www.notecalles.org/services-4-1';

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  static const _comfortTips = [
    'Puedes contar solo lo que te haga sentir comodo. No tienes que explicarlo todo de golpe.',
    'Si prefieres, deja tu nombre en blanco. El informe puede enviarse de forma anonima.',
    'Tomate tu tiempo. Respirar hondo antes de escribir tambien ayuda.',
    'Empieza por lo mas importante: que paso, donde ocurrio y quien estaba cerca.',
  ];

  late final Timer _tipTimer;

  Timer? _recoveryTimer;
  Timer? _recoveryPromptTimer;

  bool _showReportPanel = false;
  bool _showRecoveryPrompt = false;
  int _tipIndex = 0;
  int _recoveryCountdown = 5;
  ReportDraft _liveDraft = const ReportDraft();
  ReportDraft? _recoverableDraft;
  ReportDraft? _restoredDraft;

  @override
  void initState() {
    super.initState();
    _tipTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted) return;
      setState(() => _tipIndex = (_tipIndex + 1) % _comfortTips.length);
    });
  }

  @override
  void dispose() {
    _tipTimer.cancel();
    _recoveryTimer?.cancel();
    _recoveryPromptTimer?.cancel();
    super.dispose();
  }

  void _openReportPanel([ReportDraft? draft]) {
    _recoveryTimer?.cancel();
    _hideRecoveryPrompt();
    setState(() {
      _restoredDraft = draft;
      _liveDraft = draft ?? const ReportDraft();
      _showReportPanel = true;
    });
  }

  void _closeReportPanel() {
    final draftToSave = _liveDraft;

    _recoveryTimer?.cancel();
    _hideRecoveryPrompt();

    setState(() {
      _showReportPanel = false;
      _restoredDraft = null;
    });

    if (!draftToSave.hasContent) {
      _recoverableDraft = null;
      return;
    }

    _recoverableDraft = draftToSave;
    _liveDraft = const ReportDraft();
    _recoveryTimer = Timer(const Duration(seconds: 30), () {
      if (!mounted || _recoverableDraft == null) return;
      _showRecoveryPromptWithCountdown();
    });
  }

  void _handleDraftChanged(ReportDraft draft) {
    _liveDraft = draft;
  }

  void _handleReportSubmitted() {
    _recoveryTimer?.cancel();
    _recoveryPromptTimer?.cancel();
    _recoverableDraft = null;
    _restoredDraft = null;
    _liveDraft = const ReportDraft();
    _showRecoveryPrompt = false;
    _recoveryCountdown = 5;
  }

  void _hideRecoveryPrompt() {
    _recoveryPromptTimer?.cancel();
    if (!mounted || !_showRecoveryPrompt) return;
    setState(() {
      _showRecoveryPrompt = false;
      _recoveryCountdown = 5;
    });
  }

  void _showRecoveryPromptWithCountdown() {
    _recoveryPromptTimer?.cancel();
    if (!mounted || _recoverableDraft == null) return;

    setState(() {
      _showRecoveryPrompt = true;
      _recoveryCountdown = 5;
    });

    _recoveryPromptTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_recoveryCountdown <= 1) {
        timer.cancel();
        setState(() {
          _showRecoveryPrompt = false;
          _recoveryCountdown = 5;
        });
        return;
      }

      setState(() => _recoveryCountdown -= 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isCompactPhone = width < 600;
    final isPhoneLayout = width < 720;
    final isWideLayout = width >= 1040;
    final mascotTiny = width < 430;

    final shell = _InfoScreenShell.build(
      context: context,
      showReportPanel: _showReportPanel,
      restoredDraft: _restoredDraft,
      onDraftChanged: _handleDraftChanged,
      onSubmitted: _handleReportSubmitted,
      onCloseReport: _closeReportPanel,
      isPhoneLayout: isPhoneLayout,
      isWideLayout: isWideLayout,
    );

    return Scaffold(
      appBar: _InfoAppBar(isCompactPhone: isCompactPhone, showReportPanel: _showReportPanel),
      body: Stack(
        children: [
          const Positioned.fill(child: _BackgroundGradient()),
          Positioned.fill(
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  width >= 1200 ? 24 : (isCompactPhone ? 10 : 16),
                  isCompactPhone ? 10 : 16,
                  width >= 1200 ? 24 : (isCompactPhone ? 10 : 16),
                  isCompactPhone ? 84 : 16,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.02),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: _ScreenFrame(
                    key: ValueKey(_showReportPanel),
                    child: shell,
                  ),
                ),
              ),
            ),
          ),
          if (!_showReportPanel || isWideLayout)
            Positioned(
              left: 16,
              bottom: 16,
              child: PointerInterceptor(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: mascotTiny ? 76 : isPhoneLayout ? 220 : 320,
                  ),
                  child: ComfortMascot(
                    message: _comfortTips[_tipIndex],
                    compact: isPhoneLayout,
                    tiny: mascotTiny,
                  ),
                ),
              ),
            ),
          if (_showRecoveryPrompt)
            RecoveryOverlay(
              secondsLeft: _recoveryCountdown,
              onDismiss: _hideRecoveryPrompt,
              onRecover: () {
                final draft = _recoverableDraft;
                if (draft == null) return;
                _openReportPanel(draft);
              },
            ),
        ],
      ),
      floatingActionButton: PointerInterceptor(
        child: AnimatedScale(
          scale: _showRecoveryPrompt ? 0.96 : 1,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: AnimatedSlide(
            offset: _showRecoveryPrompt ? const Offset(0, 0.08) : Offset.zero,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: FloatingActionButton.extended(
              onPressed: _showReportPanel ? _closeReportPanel : _openReportPanel,
              icon: Icon(
                _showReportPanel
                    ? Icons.close_fullscreen_rounded
                    : Icons.report_problem_rounded,
              ),
              label: Text(
                _showReportPanel ? 'Ocultar Denuncia' : 'Realizar Denuncia',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              elevation: 4,
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoScreenShell {
  const _InfoScreenShell._();

  static Widget build({
    required BuildContext context,
    required bool showReportPanel,
    required ReportDraft? restoredDraft,
    required ValueChanged<ReportDraft> onDraftChanged,
    required VoidCallback onSubmitted,
    required VoidCallback onCloseReport,
    required bool isPhoneLayout,
    required bool isWideLayout,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final infoPane = info_screen_body.buildInfoScreenBody(
      context: context,
      colorScheme: colorScheme,
      infoUrl: InfoScreen.infoUrl,
    );

    if (!showReportPanel) {
      return infoPane;
    }

    final reportPane = ReportPanel(
      initialDraft: restoredDraft,
      onDraftChanged: onDraftChanged,
      onSubmitted: onSubmitted,
      onClose: onCloseReport,
    );

    if (isWideLayout) {
      return Row(
        children: [
          Expanded(child: infoPane),
          VerticalDivider(
            width: 1,
            thickness: 1,
            color: colorScheme.outlineVariant,
          ),
          Expanded(child: reportPane),
        ],
      );
    }

    if (isPhoneLayout) {
      return reportPane;
    }

    return Column(
      children: [
        Expanded(child: infoPane),
        Divider(
          height: 1,
          thickness: 1,
          color: colorScheme.outlineVariant,
        ),
        Expanded(child: reportPane),
      ],
    );
  }
}

class _InfoAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _InfoAppBar({required this.isCompactPhone, required this.showReportPanel});

  final bool isCompactPhone;
  final bool showReportPanel;

  @override
  Size get preferredSize => Size.fromHeight(isCompactPhone ? 70 : 76);

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppBar(
      toolbarHeight: preferredSize.height,
      title: Row(
        children: [
          Container(
            width: isCompactPhone ? 38 : 42,
            height: isCompactPhone ? 38 : 42,
            padding: EdgeInsets.all(isCompactPhone ? 5 : 6),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: buildBrandLogo(
              size: isCompactPhone ? 28 : 30,
              fallback: Icon(
                Icons.shield_rounded,
                color: colorScheme.onSecondary,
              ),
            ),
          ),
          SizedBox(width: isCompactPhone ? 10 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Escuela segura APP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: isCompactPhone ? 17 : 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!isCompactPhone) ...[
                  const SizedBox(height: 2),
                  const Text(
                    'Acompanamiento y denuncia segura',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      actions: isCompactPhone
          ? null
          : [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(child: _StatusPill(showReportPanel: showReportPanel)),
              ),
            ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.showReportPanel});

  final bool showReportPanel;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.28)),
      ),
      child: Text(
        showReportPanel ? 'Modo denuncia' : 'Espacio seguro',
        style: TextStyle(
          color: colorScheme.onSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _BackgroundGradient extends StatelessWidget {
  const _BackgroundGradient();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.secondary.withValues(alpha: 0.08),
            colorScheme.surface,
            Colors.white,
          ],
        ),
      ),
    );
  }
}

class _ScreenFrame extends StatelessWidget {
  const _ScreenFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.74),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: child,
      ),
    );
  }
}

class ComfortMascot extends StatelessWidget {
  const ComfortMascot({
    super.key,
    required this.message,
    this.compact = false,
    this.tiny = false,
  });

  final String message;
  final bool compact;
  final bool tiny;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!compact && !tiny)
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Container(
              key: ValueKey(message),
              width: 260,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colorScheme.outlineVariant),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: Text(
                message,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 13,
                  height: 1.35,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        SizedBox(height: compact || tiny ? 0 : 10),
        Container(
          constraints: BoxConstraints(minWidth: tiny ? 64 : compact ? 88 : 78),
          padding: EdgeInsets.symmetric(
            horizontal: tiny ? 8 : compact ? 12 : 10,
            vertical: tiny ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(tiny || compact ? 999 : 28),
            border: Border.all(color: colorScheme.outlineVariant),
            boxShadow: const [
              BoxShadow(
                color: Color(0x22000000),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: tiny ? 42 : compact ? 48 : 58,
                height: tiny ? 42 : compact ? 48 : 58,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white,
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.18),
                  ),
                ),
                child: buildBrandLogo(
                  size: tiny ? 34 : compact ? 40 : 48,
                  fit: BoxFit.contain,
                  fallback: Icon(
                    Icons.shield_rounded,
                    color: colorScheme.onPrimaryContainer,
                    size: 30,
                  ),
                ),
              ),
              if (compact && !tiny) ...[
                const SizedBox(width: 10),
                SizedBox(
                  width: 132,
                  child: Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: 12,
                      height: 1.25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class RecoveryOverlay extends StatelessWidget {
  const RecoveryOverlay({
    super.key,
    required this.secondsLeft,
    required this.onRecover,
    required this.onDismiss,
  });

  final int secondsLeft;
  final VoidCallback onRecover;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;

    return Positioned.fill(
      child: ColoredBox(
        color: colorScheme.secondary.withValues(alpha: 0.08),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PointerInterceptor(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width < 720 ? 420 : 460),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, (1 - value) * 18),
                        child: child,
                      ),
                    );
                  },
                  child: RecoveryPromptCard(
                    secondsLeft: secondsLeft,
                    onRecover: onRecover,
                    onDismiss: onDismiss,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class RecoveryPromptCard extends StatelessWidget {
  const RecoveryPromptCard({
    super.key,
    required this.secondsLeft,
    required this.onRecover,
    required this.onDismiss,
  });

  final int secondsLeft;
  final VoidCallback onRecover;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCompact = MediaQuery.of(context).size.width < 520;

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.all(isCompact ? 14 : 16),
        decoration: BoxDecoration(
          color: colorScheme.secondary,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: colorScheme.primary.withValues(alpha: 0.35)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Flex(
          direction: isCompact ? Axis.vertical : Axis.horizontal,
          crossAxisAlignment:
              isCompact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.restore_rounded, color: colorScheme.onPrimary),
            ),
            SizedBox(width: isCompact ? 0 : 14, height: isCompact ? 12 : 0),
            Expanded(
              child: _RecoveryContent(secondsLeft: secondsLeft),
            ),
            if (isCompact) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: onDismiss, child: const Text('No')),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: onRecover, child: const Text('Recuperar')),
                ],
              ),
            ] else ...[
              const SizedBox(width: 12),
              TextButton(onPressed: onDismiss, child: const Text('No')),
              const SizedBox(width: 8),
              FilledButton(onPressed: onRecover, child: const Text('Recuperar')),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecoveryContent extends StatelessWidget {
  const _RecoveryContent({required this.secondsLeft});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hay un borrador guardado',
          style: TextStyle(
            color: colorScheme.onSecondary,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Quieres recuperar la informacion del formulario?',
          style: TextStyle(
            color: colorScheme.onSecondary.withValues(alpha: 0.9),
            fontSize: 13,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 7,
                  value: secondsLeft / 5,
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.22),
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.tertiary),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _RecoveryCountdownBadge(secondsLeft: secondsLeft),
          ],
        ),
      ],
    );
  }
}

class _RecoveryCountdownBadge extends StatelessWidget {
  const _RecoveryCountdownBadge({required this.secondsLeft});

  final int secondsLeft;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${secondsLeft}s',
        style: TextStyle(
          color: colorScheme.primary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
