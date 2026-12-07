import 'package:flutter/material.dart';

import '../../../core/extensions/app_localization.dart';
import '../../../core/utils/humanize_text.dart';
import '../theme/theme.dart';
import 'status_pill.dart';

/// Why an attendant is no longer on a slot (leave approved, removed by a
/// supervisor, ...). The backend reason is a free string, so it is made
/// readable rather than translated.
class UnassignedReasonChip extends StatelessWidget {
  /// Creates an [UnassignedReasonChip].
  const UnassignedReasonChip({super.key, required this.reason});

  /// Raw `unassigned_reason` from the backend.
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final label = humanizeKey(reason ?? '');

    return StatusPill.tone(
      label: label.isEmpty ? context.locale.unassigned : label,
      color: context.color.warning,
      icon: Icons.person_off_outlined,
    );
  }
}
