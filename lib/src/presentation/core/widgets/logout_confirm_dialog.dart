import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../core/extensions/app_localization.dart';
import '../theme/theme.dart';

class LogoutConfirmDialog extends StatelessWidget {
  const LogoutConfirmDialog({super.key, required this.onConfirm});

  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: context.color.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radius.r12),
      ),
      title: Text(
        context.locale.logout,
        style: context.textStyle.titleMedium.copyWith(
          color: context.color.text.primary,
        ),
      ),
      content: Text(
        context.locale.logoutConfirmMessage,
        style: context.textStyle.bodyRegular.copyWith(
          color: context.color.text.secondary,
        ),
      ),
      actionsPadding: EdgeInsets.all(context.dimensions.spacing.s16),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: context.color.borderSubtle),
                  foregroundColor: context.color.text.secondary,
                ),
                onPressed: () => context.pop(),
                child: Text(
                  context.locale.cancel,
                  style: context.textStyle.labelLarge.copyWith(
                    color: context.color.text.secondary,
                  ),
                ),
              ),
            ),
            Gap(context.dimensions.spacing.s8),
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: context.color.error,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(context.radius.r6),
                  ),
                ),
                onPressed: () {
                  context.pop();
                  onConfirm();
                },
                child: Text(
                  context.locale.confirm,
                  style: context.textStyle.labelLarge.copyWith(
                    color: context.color.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
