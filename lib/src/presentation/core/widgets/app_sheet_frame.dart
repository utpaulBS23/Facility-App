import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../theme/theme.dart';
import 'text/typography.dart';

/// Opens [builder] as the app's bottom sheet: it sizes to its content, rises
/// above the keyboard, and resolves to whatever the sheet pops.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: builder,
  );
}

/// The chrome of a form bottom sheet: grab handle, a title row with a close
/// button, a scrollable [child], and an optional pinned [footer].
///
/// WHY shared: the date range, entry date and edit-entry sheets all share this
/// frame; each supplies only its body and its buttons.
class AppSheetFrame extends StatelessWidget {
  const AppSheetFrame({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.onClose,
  });

  final String title;
  final Widget child;
  final Widget? footer;

  /// Defaults to closing the sheet.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final color = context.color;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        decoration: BoxDecoration(
          color: color.onPrimary,
          borderRadius: BorderRadius.vertical(top: Radius.circular(radius.r16)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Gap(spacing.s12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: color.border,
                  borderRadius: BorderRadius.circular(radius.r4),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.s16,
                  spacing.s12,
                  spacing.s8,
                  spacing.s4,
                ),
                child: Row(
                  children: [
                    Expanded(child: TitleMediumText(title)),
                    IconButton(
                      onPressed: onClose ?? () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close_rounded, color: color.icon),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: spacing.s16),
                  child: child,
                ),
              ),
              if (footer != null)
                Padding(padding: EdgeInsets.all(spacing.s16), child: footer),
            ],
          ),
        ),
      ),
    );
  }
}
