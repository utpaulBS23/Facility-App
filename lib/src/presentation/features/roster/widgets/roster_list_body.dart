part of '../view/roster_list_page.dart';

class _RosterListBody extends ConsumerWidget {
  const _RosterListBody({required this.rosterState, required this.onRosterTap});

  final AsyncValue<RosterListEntity?> rosterState;
  final ValueChanged<RosterEntity> onRosterTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return rosterState.when(
      loading: () =>
          ListPageShimmer(itemBuilder: (_) => const RosterItemShimmer()),
      error: (err, _) =>
          Center(child: _ErrorText(err.localizedMessage(context))),
      data: (data) => LoadMoreListener(
        onLoadMore: () => ref.read(rosterListProvider.notifier).loadMore(),
        child: _RosterList(
          rosters: data?.rosters ?? const [],
          hasMore: data != null && data.currentPage < data.lastPage,
          onTap: onRosterTap,
        ),
      ),
    );
  }
}

class _RosterList extends StatelessWidget {
  const _RosterList({
    required this.rosters,
    required this.hasMore,
    required this.onTap,
  });

  final List<RosterEntity> rosters;
  final bool hasMore;
  final ValueChanged<RosterEntity> onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    if (rosters.isEmpty) {
      return Center(
        child: Text(
          context.locale.noRostersFound,
          style: context.textStyle.bodyMedium.copyWith(
            color: context.color.text.secondary,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        spacing.s16,
        spacing.s12,
        spacing.s16,
        spacing.s96,
      ),
      itemCount: rosters.length + (hasMore ? 1 : 0),
      separatorBuilder: (context, index) => Gap(spacing.s12),
      itemBuilder: (context, index) {
        if (index == rosters.length) return const LoadMoreFooter();

        return _RosterCard(
          roster: rosters[index],
          onTap: () => onTap(rosters[index]),
        );
      },
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: context.textStyle.bodyMedium.copyWith(
        color: context.color.text.secondary,
      ),
      textAlign: TextAlign.center,
    );
  }
}
