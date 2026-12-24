import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../core/extensions/app_localization.dart';
import '../../../domain/entities/issue_iteration_entity.dart';
import '../theme/theme.dart';
import '../utils/date_formatter.dart';

class IssueHistoryStepper extends StatefulWidget {
  const IssueHistoryStepper({
    super.key,
    required this.iterations,
  });

  final List<IssueIterationEntity> iterations;

  @override
  State<IssueHistoryStepper> createState() => _IssueHistoryStepperState();
}

class _IssueHistoryStepperState extends State<IssueHistoryStepper> {
  late PageController _pageController;
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;

    // Group iterations by round (completed + reopen as one step)
    final steps = _groupIterationsByRound();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing.s16),
          child: Text(
            context.locale.history,
            style: context.textStyle.headline2xlTiny.copyWith(
              fontWeight: FontWeight.bold,
              color: color.text.primary,
            ),
          ),
        ),
        Gap(spacing.s12),

        // Step indicators (pills)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: spacing.s16),
          child: Row(
            children: List.generate(
              steps.length,
              (i) => Padding(
                padding: EdgeInsets.only(right: spacing.s8),
                child: GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      i,
                      duration: Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: spacing.s12,
                      vertical: spacing.s6,
                    ),
                    decoration: BoxDecoration(
                      color: i == _currentStep
                          ? color.primary
                          : color.borderSubtle,
                      borderRadius: BorderRadius.circular(
                        context.dimensions.radius.r20,
                      ),
                      border: i == _currentStep
                          ? Border.all(color: color.primary)
                          : Border.all(color: color.borderSubtle),
                    ),
                    child: Text(
                      'Round ${i + 1}',
                      style: context.textStyle.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                        color: i == _currentStep
                            ? color.onPrimary
                            : color.text.secondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Gap(spacing.s12),

        // Page view for steps
        SizedBox(
          height: 400,
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentStep = index;
              });
            },
            itemCount: steps.length,
            itemBuilder: (context, index) {
              return _StepCard(
                step: steps[index],
                stepNumber: index + 1,
                totalSteps: steps.length,
              );
            },
          ),
        ),

        Gap(spacing.s16),

        // Timeline dots at bottom
        Center(
          child: Wrap(
            spacing: spacing.s6,
            children: List.generate(
              steps.length,
              (i) => Container(
                width: spacing.s8,
                height: spacing.s8,
                decoration: BoxDecoration(
                  color: i == _currentStep
                      ? color.primary
                      : color.borderSubtle,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<_RoundStep> _groupIterationsByRound() {
    final steps = <_RoundStep>[];
    final completedMap = <String, IssueIterationEntity>{};
    final reopenMap = <String, IssueIterationEntity>{};

    // Group by round identifier (timestamp + action)
    for (final iter in widget.iterations) {
      if (iter.action == 'completed') {
        completedMap[iter.timestamp.toString()] = iter;
      } else if (iter.action == 'reopened') {
        reopenMap[iter.timestamp.toString()] = iter;
      }
    }

    // Create steps: each step = one completion round
    var roundNumber = 1;
    for (final completedIter in completedMap.values) {
      steps.add(
        _RoundStep(
          round: roundNumber,
          completed: completedIter,
          reopen: null, // Will be populated from reopenMap if exists
        ),
      );
      roundNumber++;
    }

    return steps;
  }
}

class _RoundStep {
  final int round;
  final IssueIterationEntity completed;
  final IssueIterationEntity? reopen;

  _RoundStep({
    required this.round,
    required this.completed,
    this.reopen,
  });
}

class _StepCard extends StatefulWidget {
  const _StepCard({
    required this.step,
    required this.stepNumber,
    required this.totalSteps,
  });

  final _RoundStep step;
  final int stepNumber;
  final int totalSteps;

  @override
  State<_StepCard> createState() => _StepCardState();
}

class _StepCardState extends State<_StepCard> {
  late PageController _photoController;
  int _currentPhoto = 0;

  @override
  void initState() {
    super.initState();
    _photoController = PageController();
  }

  @override
  void dispose() {
    _photoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final textStyle = context.textStyle;

    // Check if this is a "live" round (started/reopened state)
    final isLiveRound = widget.step.completed.action == 'started' ||
                        (widget.step.completed.action == 'reopened' && widget.step.reopen == null);

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: spacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Gap(spacing.s12),

          // Live round indicator
          if (isLiveRound)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: spacing.s12,
                vertical: spacing.s8,
              ),
              decoration: BoxDecoration(
                color: color.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(
                  context.dimensions.radius.r10,
                ),
                border: Border.all(
                  color: color.info.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                '● Live Round - In Progress',
                style: textStyle.bodySmall.copyWith(
                  color: color.info,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else
            // Completion section
            _SectionHeader(
              icon: Icons.check_circle_outline_rounded,
              title: 'Completed',
              color: color.success,
            ),
          Gap(spacing.s12),

          // Only show timestamp/user for completed rounds
          if (!isLiveRound) ...[
            Text(
              DateFormatter.timestamp(widget.step.completed.timestamp.toLocal()),
              style: textStyle.bodySmall.copyWith(
                color: color.text.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Gap(spacing.s4),

            if (widget.step.completed.user != null)
              Text(
                'By ${widget.step.completed.user}',
                style: textStyle.bodySmall.copyWith(
                  color: color.text.secondary,
                ),
              ),
            Gap(spacing.s12),

            // Completion photos carousel
            if (widget.step.completed.photoUrl != null)
              _PhotoCarousel(
                photoUrl: widget.step.completed.photoUrl!,
                photoAlt: widget.step.completed.photoAlt,
              ),
          ] else
            Text(
              'No completion yet',
              style: textStyle.bodySmall.copyWith(
                color: color.text.secondary,
                fontStyle: FontStyle.italic,
              ),
            ),

          Gap(spacing.s16),

          // Reopen section (if exists)
          if (widget.step.reopen != null) ...[
            _SectionHeader(
              icon: Icons.refresh_rounded,
              title: 'Reopened',
              color: color.error,
            ),
            Gap(spacing.s8),

            Text(
              DateFormatter.timestamp(widget.step.reopen!.timestamp.toLocal()),
              style: textStyle.bodySmall.copyWith(
                color: color.text.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            Gap(spacing.s4),

            if (widget.step.reopen!.user != null)
              Text(
                'By ${widget.step.reopen!.user}',
                style: textStyle.bodySmall.copyWith(
                  color: color.text.secondary,
                ),
              ),
            Gap(spacing.s12),

            // Reopen reason
            if (widget.step.reopen!.reason != null &&
                widget.step.reopen!.reason!.trim().isNotEmpty)
              Container(
                padding: EdgeInsets.all(spacing.s10),
                decoration: BoxDecoration(
                  color: color.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(
                    context.dimensions.radius.r10,
                  ),
                  border: Border.all(
                    color: color.error.withValues(alpha: 0.3),
                  ),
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
                    Gap(spacing.s4),
                    Text(
                      widget.step.reopen!.reason!,
                      style: textStyle.bodySmall.copyWith(
                        color: color.error,
                      ),
                    ),
                  ],
                ),
              ),
            Gap(spacing.s12),

            // Reopen photo
            if (widget.step.reopen!.photoUrl != null)
              _PhotoCarousel(
                photoUrl: widget.step.reopen!.photoUrl!,
                photoAlt: widget.step.reopen!.photoAlt,
              ),
          ],

          Gap(spacing.s16),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.icon,
    required this.title,
    required this.color,
  });

  final IconData icon;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;

    return Row(
      children: [
        Icon(
          icon,
          color: color,
          size: 20,
        ),
        Gap(spacing.s8),
        Text(
          title,
          style: context.textStyle.bodyMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: context.color.text.primary,
          ),
        ),
      ],
    );
  }
}

class _PhotoCarousel extends StatefulWidget {
  const _PhotoCarousel({
    required this.photoUrl,
    this.photoAlt,
  });

  final String photoUrl;
  final String? photoAlt;

  @override
  State<_PhotoCarousel> createState() => _PhotoCarouselState();
}

class _PhotoCarouselState extends State<_PhotoCarousel> {
  @override
  Widget build(BuildContext context) {
    final spacing = context.dimensions.spacing;
    final color = context.color;

    return ClipRRect(
      borderRadius: BorderRadius.circular(context.dimensions.radius.r10),
      child: Image.network(
        widget.photoUrl,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: color.borderSubtle,
            height: 200,
            child: Center(
              child: SizedBox(
                width: spacing.s24,
                height: spacing.s24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                      : null,
                  valueColor: AlwaysStoppedAnimation(color.primary),
                ),
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => Container(
          color: color.borderSubtle,
          height: 200,
          child: Center(
            child: Icon(
              Icons.image_not_supported_rounded,
              color: color.text.secondary,
              size: 32,
            ),
          ),
        ),
      ),
    );
  }
}