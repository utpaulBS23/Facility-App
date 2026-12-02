import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/base/result.dart';
import '../../../../core/di/dependency_injection.dart';
import '../../../../core/extensions/app_localization.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/login_entity.dart';
import '../../../../domain/entities/task_entity.dart';
import '../../../core/application_state/session_provider/session_provider.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../../../core/widgets/filter_icon_button.dart';
import '../../../core/widgets/filter_sheet.dart';
import '../../../core/widgets/permission_gate.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../core/widgets/text/typography.dart';
import '../riverpod/tasks_provider.dart';
import '../widgets/task_proof_bottom_sheet.dart';
import '../../../core/widgets/menu_item_app_bar.dart';
import '../../../../domain/entities/menu_item_key.dart';

part '../widgets/task_card.dart';

enum _TaskTab { open, inProgress, resolved }

// WHY: task_issues.status query values — see Issue List API testing notes.
extension on _TaskTab {
  String get apiStatus => switch (this) {
    _TaskTab.open => 'open',
    _TaskTab.inProgress => 'in_progress',
    _TaskTab.resolved => 'resolved',
  };

  String label(BuildContext context) => switch (this) {
    _TaskTab.open => context.locale.open,
    _TaskTab.inProgress => context.locale.inProgress,
    _TaskTab.resolved => context.locale.resolved,
  };
}

/// The status and facility the list is scoped to; a null facility is all.
typedef _TaskFilter = ({_TaskTab status, int? facilityId});

const _TaskFilter _defaultFilter = (status: _TaskTab.open, facilityId: null);

class TaskPage extends ConsumerStatefulWidget {
  const TaskPage({super.key});

  @override
  ConsumerState<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends ConsumerState<TaskPage> {
  _TaskTab _selectedTab = _TaskTab.open;
  int? _selectedFacilityId;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _fetch());
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 240) {
      ref.read(tasksProvider.notifier).loadMore();
    }
  }

  void _fetch() {
    ref
        .read(tasksProvider.notifier)
        .fetch(status: _selectedTab.apiStatus, facilityId: _selectedFacilityId);
  }

  void _onTabChanged(_TaskTab tab) {
    setState(() => _selectedTab = tab);
    _fetch();
  }


  void _onRetry() => _fetch();

  Future<void> _onRefresh() async {
    final failure = await ref
        .read(tasksProvider.notifier)
        .fetch(
          status: _selectedTab.apiStatus,
          facilityId: _selectedFacilityId,
          silent: true,
        );
    if (failure != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.localizedMessage(context))),
      );
    }
  }

  _TaskFilter get _currentFilter =>
      (status: _selectedTab, facilityId: _selectedFacilityId);

  Future<void> _openFilters(List<AccessibleFacilityEntity> facilities) async {
    final result = await showFilterSheet<_TaskFilter>(
      context,
      initial: _currentFilter,
      defaults: _defaultFilter,
      sectionsBuilder: (context, draft, onChanged) => [
        FilterSection(
          title: context.locale.facilityName,
          child: FilterOptionList<int?>(
            options: [
              (value: null, label: context.locale.all),
              for (final facility in facilities)
                (
                  value: facility.id,
                  label: facility.localizedName(context.languageCode),
                ),
            ],
            selected: draft.facilityId,
            onSelected: (id) =>
                onChanged((status: draft.status, facilityId: id)),
          ),
        ),
        FilterSection(
          title: context.locale.status,
          child: FilterOptionList<_TaskTab>(
            options: [
              for (final tab in _TaskTab.values)
                (value: tab, label: tab.label(context)),
            ],
            selected: draft.status,
            onSelected: (tab) =>
                onChanged((status: tab, facilityId: draft.facilityId)),
          ),
        ),
      ],
    );
    if (result == null) return;
    setState(() {
      _selectedTab = result.status;
      _selectedFacilityId = result.facilityId;
    });
    _fetch();
  }

  void _onViewTap(TaskEntity task) =>
      context.pushNamed(Routes.taskDetail, extra: task);

  Future<void> _onAssignStaffTap(TaskEntity task) async {
    try {
      // Fetch full task details to get assignedToId before opening assign staff
      final result = await ref
          .read(getIssueDetailUseCaseProvider)
          .call(id: task.id);

      if (!mounted) return;

      switch (result) {
        case Success(:final data):
          if (data != null) {
            await context.pushNamed(Routes.assignTaskStaff, extra: data);
            if (mounted) {
              ref.read(tasksProvider.notifier).fetch(status: _selectedTab.apiStatus, facilityId: _selectedFacilityId);
            }
          }
        case Error(:final error):
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.localizedMessage(context))),
          );
      }
    } catch (_) {
      if (mounted) {
        await context.pushNamed(Routes.assignTaskStaff, extra: task);
        ref.read(tasksProvider.notifier).fetch(status: _selectedTab.apiStatus, facilityId: _selectedFacilityId);
      }
    }
  }

  Future<void> _onStartTap(TaskEntity task) async {
    final success = await ref
        .read(tasksProvider.notifier)
        .startIssue(issueId: task.id);
    if (success) {
      _onTabChanged(_TaskTab.inProgress);
    }
  }

  Future<void> _onCompleteTap(TaskEntity task) async {
    if (!task.proofRequiredOnComplete || task.hasCompletionProof) {
      try {
        final completed = await ref
            .read(tasksProvider.notifier)
            .completeIssue(issueId: task.id);
        if (completed != null) {
          _onTabChanged(_TaskTab.resolved);
        }
      } catch (_) {}
      return;
    }

    showTaskAddPhotoBottomSheet(
      context,
      onSubmit: (photoPath, alt) async {
        try {
          await ref
              .read(tasksProvider.notifier)
              .uploadMedia(taskId: task.id, photoPath: photoPath, alt: alt);
          final completed = await ref
              .read(tasksProvider.notifier)
              .completeIssue(issueId: task.id);
          if (completed != null) {
            if (!context.mounted) return;
            Navigator.of(context).pop();
            _onTabChanged(_TaskTab.resolved);
          }
        } catch (_) {
          if (!context.mounted) return;
          Navigator.of(context).pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final taskState = ref.watch(tasksProvider);
    final facilities =
        ref.watch(userSessionProvider)?.accessibleFacilities ??
        const <AccessibleFacilityEntity>[];
    final hasFacilityFilter = facilities.length > 1;

    return Scaffold(
      backgroundColor: context.color.scaffoldBackground,
      appBar: MenuItemAppBar(
        itemKey: MenuItemKey.issue,
        fallbackTitle: context.locale.issues.trim(),
        isTabByDefault: true,
        actions: [
          // WHY two shapes: with one facility the status is the only filter,
          // and a lone filter keeps its own control (the tab bar below); two
          // go in the filter sheet.
          if (hasFacilityFilter)
            FilterIconButton(
              hasActiveFilter: _currentFilter != _defaultFilter,
              onPressed: () => _openFilters(facilities),
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!hasFacilityFilter)
            _TaskTabBar(selectedTab: _selectedTab, onTabChanged: _onTabChanged),
          Expanded(
            child: taskState.when(
              loading: () => ListPageShimmer(
                itemBuilder: (_) => const TaskItemShimmer(),
              ),
              error: (err, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      err.localizedMessage(context),
                      style: context.textStyle.bodyMedium.copyWith(
                        color: context.color.text.secondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Gap(spacing.s16),
                    TextButton(
                      onPressed: _onRetry,
                      child: Text(context.locale.retry),
                    ),
                  ],
                ),
              ),
              data: (tasks) {
                if (tasks.isEmpty) {
                  // WHY scrollable: pull to refresh needs a scroll view even
                  // when the list is empty.
                  return RefreshIndicator(
                    onRefresh: _onRefresh,
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(spacing.s24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.task_alt_outlined,
                                    size: 48,
                                    color: context.color.icon,
                                  ),
                                  Gap(spacing.s16),
                                  Text(
                                    context.locale.noTasksFound,
                                    style: context.textStyle.bodyMedium
                                        .copyWith(
                                          color: context.color.text.secondary,
                                        ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                final hasMore = ref.read(tasksProvider.notifier).hasMore;
                return RefreshIndicator(
                  onRefresh: _onRefresh,
                  child: ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.all(spacing.s16),
                    itemCount: tasks.length + (hasMore ? 1 : 0),
                    separatorBuilder: (_, _) => Gap(spacing.s12),
                    itemBuilder: (_, i) {
                      if (i >= tasks.length) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return _TaskCard(
                        task: tasks[i],
                        onTap: () => _onViewTap(tasks[i]),
                        onStartTap: () => _onStartTap(tasks[i]),
                        onCompleteTap: () => _onCompleteTap(tasks[i]),
                        onAssignStaffTap: () async => _onAssignStaffTap(tasks[i]),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TaskTabBar extends StatelessWidget {
  const _TaskTabBar({required this.selectedTab, required this.onTabChanged});

  final _TaskTab selectedTab;
  final void Function(_TaskTab) onTabChanged;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Container(
      color: context.color.onPrimary,
      padding: EdgeInsets.symmetric(
        horizontal: spacing.s16,
        vertical: spacing.s8,
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: context.color.borderSubtle),
          borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
        ),
        child: Row(
          children: [
            _Tab(
              label: context.locale.open,
              isSelected: selectedTab == _TaskTab.open,
              onTap: () => onTabChanged(_TaskTab.open),
            ),
            Container(width: 1, height: 44, color: context.color.borderSubtle),
            _Tab(
              label: context.locale.inProgress,
              isSelected: selectedTab == _TaskTab.inProgress,
              onTap: () => onTabChanged(_TaskTab.inProgress),
            ),
            Container(width: 1, height: 44, color: context.color.borderSubtle),
            _Tab(
              label: context.locale.resolved,
              isSelected: selectedTab == _TaskTab.resolved,
              onTap: () => onTabChanged(_TaskTab.resolved),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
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

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? context.color.brandSubtle : Colors.transparent,
            borderRadius: BorderRadius.circular(context.dimensions.radius.r12),
          ),
          padding: EdgeInsets.symmetric(vertical: spacing.s12),
          alignment: Alignment.center,
          child: Text(
            label,
            style: context.textStyle.bodySmall.copyWith(
              color: isSelected
                  ? context.color.primary
                  : context.color.text.secondary,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

