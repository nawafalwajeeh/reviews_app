import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/containers/glass_container.dart';
import 'package:reviews_app/features/personalization/controllers/settings_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../../../common/widgets/texts/section_heading.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SettingsController.instance;

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          AppLocalizations.of(context).notificationPreferences,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          children: [
            // Master Switch
            GlassContainer(
              padding: const EdgeInsets.all(AppSizes.md),
              opacity: 0.1,
              blur: 10,
              child: Obx(
                () => SwitchListTile(
                  value: controller.enableNotifications.value,
                  onChanged: (value) {
                    AppHelperFunctions.triggerHapticFeedback();
                    controller.toggleMasterNotifications(value);
                  },
                  title: Text(
                    AppLocalizations.of(context).allowNotifications,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  subtitle: Text(
                    AppLocalizations.of(context).pauseAllNotifications,
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: controller.enableNotifications.value
                          ? AppColors.primaryColor.withValues(alpha: 0.1)
                          : Colors.grey.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      controller.enableNotifications.value
                          ? Iconsax.notification_bing
                          : Iconsax.notification,
                      color: controller.enableNotifications.value
                          ? AppColors.primaryColor
                          : Colors.grey,
                    ),
                  ),
                  activeThumbColor: AppColors.primaryColor,
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Content
            Obx(
              () => Opacity(
                // Dim the rest if disabled
                opacity: controller.enableNotifications.value ? 1.0 : 0.5,
                child: AbsorbPointer(
                  absorbing: !controller.enableNotifications.value,
                  child: Column(
                    children: [
                      _buildSection(
                        context,
                        title: AppLocalizations.of(context).communication,
                        children: [
                          _buildSwitchTile(
                            context,
                            title: AppLocalizations.of(context).directMessages,
                            subtitle: AppLocalizations.of(
                              context,
                            ).chatNotificationsSubtitle,
                            icon: Iconsax.message_text,
                            value: controller.enableMessageNotifications.value,
                            onChanged: (val) =>
                                controller.toggleMessageNotifications(val),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.spaceBtwSections),
                      _buildSection(
                        context,
                        title: AppLocalizations.of(context).socialActivity,
                        children: [
                          _buildSwitchTile(
                            context,
                            title: AppLocalizations.of(
                              context,
                            ).notificationLikes,
                            subtitle: AppLocalizations.of(
                              context,
                            ).likesSubtitle,
                            icon: Iconsax.heart,
                            value: controller.enableLikeNotifications.value,
                            onChanged: (val) =>
                                controller.toggleLikeNotifications(val),
                          ),
                          _buildSwitchTile(
                            context,
                            title: AppLocalizations.of(
                              context,
                            ).notificationComments,
                            subtitle: AppLocalizations.of(
                              context,
                            ).commentsSubtitle,
                            icon: Iconsax.message,
                            value: controller.enableCommentNotifications.value,
                            onChanged: (val) =>
                                controller.toggleCommentNotifications(val),
                          ),
                          _buildSwitchTile(
                            context,
                            title: AppLocalizations.of(
                              context,
                            ).notificationNewFollowers,
                            subtitle: AppLocalizations.of(
                              context,
                            ).followersSubtitle,
                            icon: Iconsax.user_add,
                            value: controller.enableFollowerNotifications.value,
                            onChanged: (val) =>
                                controller.toggleFollowerNotifications(val),
                          ),
                          _buildSwitchTile(
                            context,
                            title: AppLocalizations.of(
                              context,
                            ).notificationReviews,
                            subtitle: AppLocalizations.of(
                              context,
                            ).reviewsSubtitle,
                            icon: Iconsax.star, // Changed to star for reviews
                            value: controller.enableReviewNotifications.value,
                            onChanged: (val) =>
                                controller.toggleReviewNotifications(val),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.spaceBtwSections),
                      _buildSection(
                        context,
                        title: AppLocalizations.of(context).appUpdates,
                        children: [
                          _buildSwitchTile(
                            context,
                            title: AppLocalizations.of(context).placeUpdates,
                            subtitle: AppLocalizations.of(
                              context,
                            ).placeUpdatesSubtitle,
                            icon: Iconsax.shop,
                            value: controller.enablePlaceNotifications.value,
                            onChanged: (val) =>
                                controller.togglePlaceNotifications(val),
                          ),
                          _buildSwitchTile(
                            context,
                            title: AppLocalizations.of(context).systemSecurity,
                            subtitle: AppLocalizations.of(
                              context,
                            ).systemSubtitle,
                            icon: Iconsax.shield_tick,
                            value: controller.enableSystemNotifications.value,
                            onChanged: (val) =>
                                controller.toggleSystemNotifications(val),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      children: [
        AppSectionHeading(title: title, showActionButton: false),
        const SizedBox(height: AppSizes.spaceBtwItems),
        GlassContainer(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.sm,
          ),
          opacity: 0.05,
          blur: 10,
          child: Column(
            children: children.asMap().entries.map((entry) {
              final index = entry.key;
              final widget = entry.value;
              return Column(
                children: [
                  widget,
                  if (index != children.length - 1)
                    const Divider(height: 1, thickness: 0.5),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return SwitchListTile(
      value: value,
      onChanged: (val) {
        AppHelperFunctions.triggerHapticFeedback();
        onChanged(val);
      },
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.labelMedium?.apply(color: AppColors.darkGrey),
      ),
      secondary: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: value
              ? AppColors.primaryColor.withValues(alpha: 0.1)
              : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 20,
          color: value ? AppColors.primaryColor : Colors.grey,
        ),
      ),
      activeThumbColor: AppColors.primaryColor,
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
    );
  }
}
