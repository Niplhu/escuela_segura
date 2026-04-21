import 'package:flutter/foundation.dart';

@immutable
class ReportDraft {
  const ReportDraft({
    this.isAnonymous = true,
    this.name = '',
    this.grade = '',
    this.description = '',
  });

  final bool isAnonymous;
  final String name;
  final String grade;
  final String description;

  bool get hasContent =>
      name.trim().isNotEmpty ||
      grade.trim().isNotEmpty ||
      description.trim().isNotEmpty;
}
