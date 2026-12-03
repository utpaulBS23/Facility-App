import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// A pill-segmented single choice. [T] is usually an enum; any type works when
/// [labelBuilder] is given, or when it is a String.
class CategoryFilterChips<T> extends StatelessWidget {
  const CategoryFilterChips({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
    this.labelBuilder,
    this.fitContent = false,
  });

  final List<T> categories;
  final T selectedCategory;
  final ValueChanged<T> onSelected;
  final String Function(BuildContext context, T category)? labelBuilder;

  /// Hug the chips instead of spanning the width. The row no longer scrolls,
  /// so use it only for a short set that fits, or inside a `FittedBox`.
  final bool fitContent;

  /// Up to this many chips share the width equally, each centred. More than
  /// this keep their own width and scroll when they overflow, centred when
  /// they fit, so long labels are never squeezed.
  static const _maxEqualChips = 4;

  String _getLabel(BuildContext context, T category) {
    if (labelBuilder != null) {
      return labelBuilder!(context, category);
    }
    return category is Enum ? category.name : category.toString();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    Widget chip(T category, {required bool expand}) {
      final isSelected = category == selectedCategory;
      final label = _getLabel(context, category);

      final chip = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onSelected(category),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: spacing.s12),
          // WHY centre: the chip fills the bar's height, so the label sits in
          // the middle of it rather than hugging the top edge.
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? color.onPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(radius.r20),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: context.textStyle.labelLarge.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? color.primary : color.text.secondary,
              ),
            ),
          ),
        ),
      );

      return expand ? Expanded(child: chip) : chip;
    }

    return Container(
      height: spacing.s40,
      padding: EdgeInsets.all(spacing.s4),
      decoration: BoxDecoration(
        color: color.borderSubtle,
        borderRadius: BorderRadius.circular(radius.r20),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          Widget row({required bool expand}) => Row(
            mainAxisSize: fitContent ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final c in categories) chip(c, expand: expand)],
          );

          if (fitContent) return row(expand: false);
          if (constraints.hasBoundedWidth &&
              categories.length <= _maxEqualChips) {
            return row(expand: true);
          }

          // WHY the min width: a short row stays centred, and a long one
          // simply scrolls from its start.
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.hasBoundedWidth
                    ? constraints.maxWidth
                    : 0,
              ),
              child: row(expand: false),
            ),
          );
        },
      ),
    );
  }
}
