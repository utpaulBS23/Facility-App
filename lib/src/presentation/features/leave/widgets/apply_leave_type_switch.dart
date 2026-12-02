import 'package:flutter/material.dart';

import '../../../../core/extensions/app_localization.dart';
import '../../../core/widgets/app_segmented_switch.dart';

enum LeaveApplicationType { own, onBehalf }

class ApplicationTypeSwitch extends StatelessWidget {
  const ApplicationTypeSwitch({
    super.key,
    required this.selectedType,
    required this.onTypeChanged,
  });

  final LeaveApplicationType selectedType;
  final ValueChanged<LeaveApplicationType> onTypeChanged;

  @override
  Widget build(BuildContext context) {
    return AppSegmentedSwitch<LeaveApplicationType>(
      segments: [
        (
          value: LeaveApplicationType.own,
          label: context.locale.own,
          icon: Icons.person_outline,
        ),
        (
          value: LeaveApplicationType.onBehalf,
          label: context.locale.onBehalf,
          icon: Icons.people_outline,
        ),
      ],
      selected: selectedType,
      onChanged: onTypeChanged,
    );
  }
}
