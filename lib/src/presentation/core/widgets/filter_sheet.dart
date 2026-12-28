import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/extensions/app_localization.dart';
import '../theme/theme.dart';
import 'category_filter_chips.dart';
import 'selection_option_tile.dart';

/// One filter inside a [showFilterSheet] modal: a chip in the row, and the
/// [child] shown under the row while that chip is selected.
class FilterSection {
  const FilterSection({required this.title, required this.child});

  final String title;
  final Widget child;
}

/// Builds the sections for the current [draft]. Call [onChanged] with the
/// edited filters; the sheet rebuilds the sections from the new draft, so a
/// section can depend on another (attendants follow the picked facility).
typedef FilterSectionsBuilder<T> =
    List<FilterSection> Function(
      BuildContext context,
      T draft,
      ValueChanged<T> onChanged,
    );

/// Opens the page's filters as one bottom sheet: a [CategoryFilterChips] row
/// naming each filter, the selected filter's content under it, and Reset /
/// Apply pinned at the bottom. Resolves to the applied filters, or null when
/// dismissed.
///
/// WHY a generic draft: the page hands in its filters as one immutable value.
/// Picking inside the sheet edits a copy, so the page (and its providers)
/// only refetch once, on Apply. Reset puts the copy back to [defaults].
///
/// Resolves a `({T value})` record internally, never a bare nullable — same
/// reason as the other picker sheets: a dismiss must not read as a pick.
Future<T?> showFilterSheet<T>(
  BuildContext context, {
  required T initial,
  required T defaults,
  required FilterSectionsBuilder<T> sectionsBuilder,
}) async {
  final result = await showModalBottomSheet<({T value})>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FilterSheet<T>(
      initial: initial,
      defaults: defaults,
      sectionsBuilder: sectionsBuilder,
    ),
  );
  return result?.value;
}

class _FilterSheet<T> extends StatefulWidget {
  const _FilterSheet({
    required this.initial,
    required this.defaults,
    required this.sectionsBuilder,
  });

  final T initial;
  final T defaults;
  final FilterSectionsBuilder<T> sectionsBuilder;

  @override
  State<_FilterSheet<T>> createState() => _FilterSheetState<T>();
}

class _FilterSheetState<T> extends State<_FilterSheet<T>> {
  late T _draft = widget.initial;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final radius = context.dimensions.radius;
    final sections = widget.sectionsBuilder(
      context,
      _draft,
      (next) => setState(() => _draft = next),
    );
    // WHY clamped: picking a value can remove a section (Attendant has no
    // meaning on the Supervisors tab), which may be the one that was open.
    final index = _selectedIndex.clamp(0, sections.length - 1);
    final section = sections[index];

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      decoration: BoxDecoration(
        color: context.color.scaffoldBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(radius.r12)),
      ),
      // WHY Material: ListTile rows inside the sections paint ink on the
      // nearest Material ancestor.
      child: Material(
        type: MaterialType.transparency,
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
                  color: context.color.borderSubtle,
                  borderRadius: BorderRadius.circular(radius.r4),
                ),
              ),
              Gap(spacing.s8),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: spacing.s16,
                  end: spacing.s4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.locale.filters,
                        style: context.textStyle.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: context.color.text.primary,
                        ),
                      ),
                    ),
                    // WHY a close button besides the drag handle: dismissing
                    // by swipe or scrim tap is not obvious to everyone.
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              // WHY hidden for one section: a single filter (e.g. only Date)
              // has nothing to switch between, so its chip is not shown.
              if (sections.length > 1) ...[
                Gap(spacing.s4),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: spacing.s16),
                  child: CategoryFilterChips<int>(
                    categories: [for (var i = 0; i < sections.length; i++) i],
                    selectedCategory: index,
                    labelBuilder: (_, i) => sections[i].title,
                    onSelected: (i) => setState(() => _selectedIndex = i),
                  ),
                ),
              ],
              Gap(spacing.s16),
              // WHY Flexible + scroll view: the sheet caps at 85% of the
              // screen and the selected filter's content scrolls inside it,
              // so a long list or the calendar never pushes Apply off screen.
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: spacing.s16),
                  child: KeyedSubtree(
                    key: ValueKey(section.title),
                    child: section.child,
                  ),
                ),
              ),
              Gap(spacing.s16),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.s16,
                  0,
                  spacing.s16,
                  spacing.s16,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: Size.fromHeight(spacing.s48),
                          side: BorderSide(color: context.color.borderSubtle),
                          foregroundColor: context.color.text.secondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(radius.r12),
                          ),
                        ),
                        onPressed: () =>
                            setState(() => _draft = widget.defaults),
                        child: Text(context.locale.reset),
                      ),
                    ),
                    Gap(spacing.s12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: Size.fromHeight(spacing.s48),
                          backgroundColor: context.color.primary,
                          foregroundColor: context.color.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(radius.r12),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.of(context).pop((value: _draft)),
                        child: Text(context.locale.applyFilters),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section body listing single-select [options] — the shared
/// [SelectionOptionTile] look, but picking edits the draft and leaves the
/// sheet open.
class FilterOptionList<V> extends StatelessWidget {
  const FilterOptionList({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<({V value, String label})> options;
  final V selected;
  final ValueChanged<V> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Column(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) Gap(spacing.s8),
          SelectionOptionTile(
            label: options[i].label,
            selected: options[i].value == selected,
            onTap: () => onSelected(options[i].value),
          ),
        ],
      ],
    );
  }
}
