import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/base/failure.dart';
import '../../../../core/extensions/app_localization.dart';
import '../../../../core/utils/digits.dart';
import '../../../../core/utiliity/validation/validation.dart';
import '../../../../core/extensions/failure_localization.dart';
import '../../../../domain/entities/profile_payloads.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/utils/app_snackbar.dart';
import '../../../core/widgets/shimmer/shimmer.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/photo_picker_card.dart' show maxPhotoBytes;
import '../riverpod/edit_profile_provider.dart';
import '../riverpod/profile_provider.dart';
import '../widgets/auth_header_icon.dart';
import '../widgets/profile_avatar_badge.dart';
import '../widgets/profile_info_divider.dart';
import '../widgets/profile_info_row.dart';
import '../widgets/profile_role_chip.dart';
import '../widgets/settings_action_tile.dart';
import '../../../core/widgets/menu_item_app_bar.dart';
import '../../../../domain/entities/menu_item_key.dart';

part 'edit_profile_page.dart';
part 'change_password_page.dart';
part 'password_reset_page.dart';
part 'otp_verification_page.dart';

class MyProfilePage extends ConsumerWidget {
  const MyProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.dimensions.spacing;
    final color = context.color;
    final textStyle = context.textStyle;

    final profileState = ref.watch(profileProvider);

    return Scaffold(
      backgroundColor: color.scaffoldBackground,
      appBar: MenuItemAppBar(
        itemKey: MenuItemKey.profile,
        fallbackTitle: context.locale.myProfile,
      ),
      body: profileState.when(
        loading: () => const DetailPageShimmer(sections: 1, rows: 5),
        error: (err, stack) => AppErrorWidget(
          message: err is Failure
              ? err.localizedMessage(context)
              : err.toString(),
          onRetry: () => ref.invalidate(profileProvider),
        ),
        data: (profile) {
          final name = profile.localizedName(context.languageCode);
          final email = profile.email.isEmpty ? '—' : profile.email;
          final phone = profile.phoneNumber.isEmpty
              ? '—'
              : context.numbers.phone(profile.phoneNumber);
          final role = profile.userType;
          final partnerName = profile.localizedPartnerName(context.languageCode);
          final partner = partnerName.isEmpty ? '—' : partnerName;

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(profileProvider);
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: spacing.s16,
                vertical: spacing.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: color.onPrimary,
                      borderRadius: BorderRadius.circular(context.radius.r12),
                      border: Border.all(color: color.borderSubtle),
                    ),
                    child: Stack(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                            vertical: spacing.s24,
                            horizontal: spacing.s16,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: Column(
                              children: [
                                ProfileAvatarBadge(
                                  initials: name,
                                  imageUrl: profile.profileImageUrl,
                                  badgeIcon: Icons.check,
                                  badgeColor: color.success,
                                ),
                                Gap(spacing.s12),
                                Text(
                                  name,
                                  style: textStyle.titleMedium.copyWith(
                                    color: color.text.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Gap(spacing.s4),
                                Text(
                                  email,
                                  style: textStyle.bodySmall.copyWith(
                                    color: color.text.secondary,
                                  ),
                                ),
                                Gap(spacing.s8),
                                ProfileRoleChip(role: role),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          top: spacing.s16,
                          right: spacing.s16,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: color.borderSubtle.withValues(alpha: 0.7),
                            ),
                            child: IconButton(
                              onPressed: () =>
                                  context.pushNamed(Routes.editProfile),
                              icon: Icon(Icons.edit_outlined,
                                  color: color.overlay),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Gap(spacing.s24),
                  Text(
                    context.locale.personalInformation,
                    style: textStyle.bodyLarge.copyWith(
                      color: color.text.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Gap(spacing.s12),
                  Container(
                    decoration: BoxDecoration(
                      color: color.onPrimary,
                      borderRadius: BorderRadius.circular(context.radius.r12),
                      border: Border.all(color: color.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        ProfileInfoRow(
                          icon: Icons.person_outline,
                          label: context.locale.name,
                          value: name,
                        ),
                        ProfileInfoDivider(),
                        ProfileInfoRow(
                          icon: Icons.translate_outlined,
                          label: context.locale.nameBangla,
                          value: profile.nameBn.isEmpty ? '—' : profile.nameBn,
                        ),
                        ProfileInfoDivider(),
                        ProfileInfoRow(
                          icon: Icons.email_outlined,
                          label: context.locale.email,
                          value: email,
                        ),
                        ProfileInfoDivider(),
                        ProfileInfoRow(
                          icon: Icons.phone_outlined,
                          label: context.locale.phoneNumber,
                          value: phone,
                        ),
                        ProfileInfoDivider(),
                        ProfileInfoRow(
                          icon: Icons.business_outlined,
                          label: context.locale.facility,
                          value: partner,
                        ),
                      ],
                    ),
                  ),
                  Gap(spacing.s16),
                  Container(
                    decoration: BoxDecoration(
                      color: color.onPrimary,
                      borderRadius: BorderRadius.circular(context.radius.r12),
                      border: Border.all(color: color.borderSubtle),
                    ),
                    child: Column(
                      children: [
                        SettingsActionTile(
                          icon: Icons.lock_outline,
                          title: context.locale.changePassword,
                          subtitle: context.locale.changePasswordSubtitle,
                          onTap: () => context.pushNamed(Routes.changePassword),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
