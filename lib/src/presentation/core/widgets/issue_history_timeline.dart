import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/extensions/app_localization.dart';
import '../../../domain/entities/issue_iteration_entity.dart';
import '../theme/theme.dart';
import '../utils/date_formatter.dart';

class IssueHistoryTimeline extends StatelessWidget {
  const IssueHistoryTimeline({super.key, required this.iterations});

  final List<IssueIterationEntity> iterations;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;

    return Container(
      padding: EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: color.onPrimary,
        borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
        border: Border.all(color: color.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.locale.history,
            style: context.textStyle.headline2xlTiny.copyWith(
              fontWeight: FontWeight.bold,
              color: color.text.primary,
            ),
          ),
          Gap(spacing.s16),
          for (var i = 0; i < iterations.length; i++)
            _IterationRow(
              iteration: iterations[i],
              isLast: i == iterations.length - 1,
            ),
        ],
      ),
    );
  }
}

class _IterationRow extends StatelessWidget {
  const _IterationRow({required this.iteration, required this.isLast});

  final IssueIterationEntity iteration;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final textStyle = context.textStyle;

    final (icon, dotColor, label) = switch (iteration.action) {
      'created' => (
        Icons.add_circle_outline_rounded,
        color.info,
        'Created',
      ),
      'started' => (
        Icons.radio_button_checked_rounded,
        color.warning,
        'Live - In Progress',
      ),
      'completed' => (
        Icons.check_circle_outline_rounded,
        color.success,
        'Completed',
      ),
      'reopened' => (
        Icons.refresh_rounded,
        color.error,
        'Reopened',
      ),
      'open' => (
        Icons.open_in_new_rounded,
        color.error,
        'Open',
      ),
      _ => (Icons.help_outline_rounded, color.text.secondary, 'Unknown'),
    };

    // Don't show connector line after live (in-progress) round
    final showConnector = !isLast && iteration.action != 'started';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                width: spacing.s12,
                height: spacing.s12,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              if (showConnector)
                Expanded(
                  child: Container(
                    width: spacing.s2,
                    color: color.borderSubtle,
                  ),
                ),
            ],
          ),
          Gap(spacing.s6),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : spacing.s12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textStyle.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color.text.primary,
                  ),
                ),
                Gap(spacing.s2),
                Text(
                  DateFormatter.timestamp(iteration.timestamp.toLocal()),
                  style: textStyle.bodySmall.copyWith(
                    color: color.text.secondary,
                  ),
                ),
                if (iteration.user != null) ...[
                  Gap(spacing.s2),
                  Text(
                    'By ${iteration.user}',
                    style: textStyle.bodySmall.copyWith(
                      color: color.text.secondary,
                    ),
                  ),
                ],
                if (iteration.reason != null &&
                    iteration.reason!.trim().isNotEmpty) ...[
                  Gap(spacing.s6),
                  Container(
                    padding: EdgeInsets.all(spacing.s8),
                    decoration: BoxDecoration(
                      color: color.error.withValues(alpha: 0.1),
                      borderRadius:
                          BorderRadius.circular(context.dimensions.radius.r10),
                      border: Border.all(color: color.error.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reason:',
                          style: textStyle.bodySmall.copyWith(
                            color: color.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Gap(spacing.s2),
                        Text(
                          iteration.reason!,
                          style: textStyle.bodySmall.copyWith(
                            color: color.error,
                          ),
                          maxLines: null,
                          softWrap: true,
                        ),
                      ],
                    ),
                  ),
                ],
                if (iteration.photoUrl != null) ...[
                  Gap(spacing.s8),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => Dialog(
                          backgroundColor: color.scaffoldBackground,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppBar(
                                backgroundColor: color.primary,
                                title: Text('Photo', style: textStyle.bodyMedium.copyWith(color: color.onPrimary)),
                                leading: IconButton(
                                  icon: Icon(Icons.close, color: color.onPrimary),
                                  onPressed: () => Navigator.pop(ctx),
                                ),
                              ),
                              Expanded(
                                child: Image.network(
                                  iteration.photoUrl!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: Icon(
                                        Icons.image_not_supported,
                                        color: color.text.secondary,
                                        size: 48,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(context.dimensions.radius.r10),
                      child: Image.network(
                        iteration.photoUrl!,
                        height: 80,
                        width: 80,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 80,
                            width: 80,
                            color: color.borderSubtle,
                            child: Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: color.text.secondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  if (iteration.photoAlt != null) ...[
                    Gap(spacing.s4),
                    Text(
                      iteration.photoAlt!,
                      style: textStyle.bodySmall.copyWith(
                        color: color.text.secondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }
}