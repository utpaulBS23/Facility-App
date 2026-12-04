part of '../view/new_request_page.dart';

class _UrgencySelectorCard extends StatelessWidget {
  const _UrgencySelectorCard({
    required this.selectedUrgency,
    required this.onChanged,
  });

  final SupplyUrgency selectedUrgency;
  final ValueChanged<SupplyUrgency> onChanged;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return Container(
      padding: EdgeInsets.all(spacing.s16),
      decoration: BoxDecoration(
        color: color.onPrimary,
        border: Border.all(color: color.borderSubtle),
        borderRadius: BorderRadius.circular(radius.r12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.locale.urgency,
            style: context.textStyle.bodySmall.copyWith(
              color: color.text.secondary,
            ),
          ),
          Gap(spacing.s8),
          Container(
            padding: EdgeInsets.all(spacing.s4),
            decoration: BoxDecoration(
              color: color.scaffoldBackground,
              borderRadius: BorderRadius.circular(radius.r16),
            ),
            // WHY natural-width segments in a scroll view with a minimum
            // width: centred when they fit, scrollable (never clipped) when
            // long labels or a large text scale overflow.
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final urgency in SupplyUrgency.values) ...[
                        if (urgency != SupplyUrgency.values.first)
                          Gap(spacing.s4),
                        _UrgencySegmentButton(
                          label: urgency.localizedName(context),
                          isSelected: selectedUrgency == urgency,
                          onTap: () => onChanged(urgency),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UrgencySegmentButton extends StatelessWidget {
  const _UrgencySegmentButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.s16,
          vertical: spacing.s8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? color.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(radius.r12),
          border: isSelected ? Border.all(color: color.primary) : Border.all(color: color.borderSubtle),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          style: context.textStyle.labelLarge.copyWith(
            color: isSelected ? Colors.white : color.text.secondary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
