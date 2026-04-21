import 'package:flutter/material.dart';

import 'report_draft.dart';

class ReportPanel extends StatefulWidget {
  const ReportPanel({
    super.key,
    this.initialDraft,
    this.onClose,
    this.onDraftChanged,
    this.onSubmitted,
  });

  final ReportDraft? initialDraft;
  final VoidCallback? onClose;
  final ValueChanged<ReportDraft>? onDraftChanged;
  final VoidCallback? onSubmitted;

  @override
  State<ReportPanel> createState() => _ReportPanelState();
}

class _ReportPanelState extends State<ReportPanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _gradeController = TextEditingController();
  final _descriptionController = TextEditingController();

  bool _isSending = false;
  bool _isAnonymous = true;

  @override
  void initState() {
    super.initState();
    final draft = widget.initialDraft;
    if (draft != null) {
      _isAnonymous = draft.isAnonymous;
      _nameController.text = draft.name;
      _gradeController.text = draft.grade;
      _descriptionController.text = draft.description;
    }

    _nameController.addListener(_notifyDraftChanged);
    _gradeController.addListener(_notifyDraftChanged);
    _descriptionController.addListener(_notifyDraftChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) => _notifyDraftChanged());
  }

  @override
  void dispose() {
    _nameController.removeListener(_notifyDraftChanged);
    _gradeController.removeListener(_notifyDraftChanged);
    _descriptionController.removeListener(_notifyDraftChanged);
    _nameController.dispose();
    _gradeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _notifyDraftChanged() {
    widget.onDraftChanged?.call(
      ReportDraft(
        isAnonymous: _isAnonymous,
        name: _nameController.text,
        grade: _gradeController.text,
        description: _descriptionController.text,
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    if (_isAnonymous) {
      _nameController.clear();
    }

    setState(() => _isSending = true);

    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() => _isSending = false);
    _formKey.currentState!.reset();
    _nameController.clear();
    _gradeController.clear();
    _descriptionController.clear();
    widget.onSubmitted?.call();

    messenger.showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.lock_rounded, color: Colors.white, size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tu informe se esta enviando de forma segura y anonima.',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: colorScheme.secondary,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final width = MediaQuery.of(context).size.width;
    final isCompact = width < 720;
    final singleColumnHeader = width < 460;

    return Material(
      color: colorScheme.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary.withValues(alpha: 0.08),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isCompact ? 14 : 20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ReportHeaderCard(
                        isCompact: isCompact,
                        singleColumn: singleColumnHeader,
                        onClose: widget.onClose,
                      ),
                      const SizedBox(height: 20),
                      Card(
                        child: Padding(
                          padding: EdgeInsets.all(isCompact ? 16 : 22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _GuidanceCard(),
                              const SizedBox(height: 24),
                              const _SectionLabel('Identidad'),
                              const SizedBox(height: 12),
                              _AnonymousToggle(
                                value: _isAnonymous,
                                onChanged: (value) {
                                  setState(() => _isAnonymous = value);
                                  _notifyDraftChanged();
                                },
                              ),
                              if (!_isAnonymous) ...[
                                const SizedBox(height: 12),
                                TextFormField(
                                  controller: _nameController,
                                  decoration: const InputDecoration(
                                    labelText: 'Nombre',
                                    hintText:
                                        'Escribe tu nombre si quieres identificarte',
                                    prefixIcon:
                                        Icon(Icons.person_outline_rounded),
                                  ),
                                  textInputAction: TextInputAction.next,
                                ),
                              ],
                              const SizedBox(height: 20),
                              const _SectionLabel('Contexto del curso *'),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _gradeController,
                                decoration: const InputDecoration(
                                  labelText: 'Grado o curso',
                                  hintText: 'Ej: 3ro Bachillerato, Seccion B',
                                  prefixIcon: Icon(Icons.school_outlined),
                                ),
                                textInputAction: TextInputAction.next,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Por favor ingresa tu grado o curso.';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),
                              const _SectionLabel('Relato de lo sucedido *'),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _descriptionController,
                                decoration: const InputDecoration(
                                  labelText: 'Describe lo sucedido',
                                  hintText:
                                      'Cuenta lo ocurrido con el mayor detalle posible: lugar, personas involucradas, fecha aproximada y cualquier informacion relevante.',
                                  prefixIcon: Padding(
                                    padding: EdgeInsets.only(bottom: 86),
                                    child: Icon(Icons.description_outlined),
                                  ),
                                  alignLabelWithHint: true,
                                ),
                                maxLines: 7,
                                minLines: 5,
                                textInputAction: TextInputAction.newline,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Por favor describe lo que sucedio.';
                                  }
                                  if (value.trim().length < 20) {
                                    return 'Proporciona mas detalles (minimo 20 caracteres).';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '* Campos obligatorios',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: _isSending ? null : _submitForm,
                                icon: _isSending
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: colorScheme.onSecondary,
                                        ),
                                      )
                                    : const Icon(Icons.send_rounded),
                                label: Text(
                                  _isSending
                                      ? 'Enviando...'
                                      : _isAnonymous
                                      ? 'Enviar informe anonimo'
                                      : 'Enviar informe identificado',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Center(
                                child: Text(
                                  'Este reporte se procesa de forma confidencial.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

class _ReportHeaderCard extends StatelessWidget {
  const _ReportHeaderCard({
    required this.isCompact,
    required this.singleColumn,
    required this.onClose,
  });

  final bool isCompact;
  final bool singleColumn;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.all(isCompact ? 20 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.secondary,
            colorScheme.secondary.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flex(
            direction: singleColumn ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.verified_user_rounded,
                  color: colorScheme.onPrimary,
                ),
              ),
              SizedBox(
                width: singleColumn ? 0 : 14,
                height: singleColumn ? 14 : 0,
              ),
              if (singleColumn)
                _HeaderText(colorScheme: colorScheme)
              else
                Expanded(child: _HeaderText(colorScheme: colorScheme)),
              if (onClose != null && !singleColumn)
                IconButton(
                  onPressed: onClose,
                  icon: Icon(Icons.close_rounded, color: colorScheme.onSecondary),
                  tooltip: 'Cerrar reporte',
                ),
            ],
          ),
          if (onClose != null && singleColumn) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: IconButton.filledTonal(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Cerrar reporte',
              ),
            ),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoChip(
                icon: Icons.visibility_off_rounded,
                label: 'Anonimato opcional',
                backgroundColor: colorScheme.primary.withValues(alpha: 0.16),
                foregroundColor: colorScheme.onSecondary,
              ),
              _InfoChip(
                icon: Icons.lock_rounded,
                label: 'Proceso confidencial',
                backgroundColor: colorScheme.tertiary.withValues(alpha: 0.18),
                foregroundColor: colorScheme.onSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderText extends StatelessWidget {
  const _HeaderText({required this.colorScheme});

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Formulario de informe',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colorScheme.onSecondary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Comparte lo ocurrido con calma. Tu informacion se trata con confidencialidad y puedes mantener el anonimato.',
          style: TextStyle(
            color: colorScheme.onSecondary.withValues(alpha: 0.9),
            fontSize: 14,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

class _GuidanceCard extends StatelessWidget {
  const _GuidanceCard();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(
            Icons.shield_rounded,
            color: colorScheme.onPrimaryContainer,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Describe solo lo que necesites. Si ahora mismo no recuerdas todo, puedes empezar por los hechos principales.',
              style: TextStyle(
                color: colorScheme.onPrimaryContainer,
                fontSize: 13,
                height: 1.35,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnonymousToggle extends StatelessWidget {
  const _AnonymousToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SwitchListTile.adaptive(
      value: value,
      contentPadding: EdgeInsets.zero,
      activeThumbColor: colorScheme.primary,
      activeTrackColor: colorScheme.primary.withValues(alpha: 0.35),
      title: Text(
        'Enviar de forma anonima',
        style: TextStyle(
          color: colorScheme.secondary,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        value
            ? 'Tu nombre no se mostrara en el formulario.'
            : 'Puedes indicar tu nombre si quieres que se tenga en cuenta.',
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
          height: 1.3,
        ),
      ),
      onChanged: onChanged,
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Text(
      label,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: colorScheme.secondary,
      ),
    );
  }
}
