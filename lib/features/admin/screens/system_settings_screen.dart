import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/admin/controllers/system_settings_controller.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/localization/app_localizations.dart';

class SystemSettingsScreen extends StatelessWidget {
  const SystemSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SystemSettingsController());
    final userController = UserController.instance;
    final dark = AppHelperFunctions.isDarkMode(context);
    final isSuperAdmin = userController.user.value.role == 'superAdmin';

    // Only Super Admin can access
    if (!isSuperAdmin) {
      return Scaffold(
        appBar: const CustomAppBar(showBackArrow: true),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.lock, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                txt.superAdminAccessRequired,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                txt.onlySuperAdminsSettingsAccess,
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(txt.systemSettings),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return ListView(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
              ),
              child: Row(
                children: [
                  Icon(
                    Iconsax.setting_2,
                    color: AppColors.primaryColor,
                    size: 32,
                  ),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          txt.systemConfiguration,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          txt.manageAppWideSettings,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.spaceBtwSections),

            // Anonymous Login Setting
            _buildSettingCard(
              context,
              dark,
              icon: Iconsax.user_tag,
              title: txt.anonymousLogin,
              subtitle: txt.allowAnonymousLoginSubtitle,
              value: controller.settings.value.allowAnonymousLogin,
              onChanged: (value) => controller.toggleAnonymousLogin(value),
              color: Colors.blue,
            ),

            const SizedBox(height: AppSizes.spaceBtwItems),

            // Maintenance Mode
            _buildSettingCard(
              context,
              dark,
              icon: Iconsax.warning_2,
              title: txt.maintenanceMode,
              subtitle: txt.maintenanceModeSubtitle,
              value: controller.settings.value.maintenanceMode,
              onChanged: (value) => controller.toggleMaintenanceMode(value),
              color: Colors.orange,
            ),

            const SizedBox(height: AppSizes.spaceBtwItems),

            // Minimum App Version
            _buildVersionCard(context, dark, controller),

            const SizedBox(height: AppSizes.spaceBtwSections),

            // GLOBAL CONTENT CREATION
            Text(
              txt.contentCreationControl,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.sm),
            _buildSettingCard(
              context,
              dark,
              icon: Iconsax.pause,
              title: txt.masterContentSwitch,
              subtitle: txt.masterContentSwitchSubtitle,
              value: controller.settings.value.globalContentCreationEnabled,
              onChanged: (value) =>
                  controller.toggleGlobalContentCreation(value),
              color: Colors.red,
            ),

            const SizedBox(height: AppSizes.spaceBtwSections),

            // MEDIA LIMITS
            Text(
              txt.dynamicMediaLimits,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.sm),
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.darkContainer
                    : AppColors.lightContainer,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                border: Border.all(
                  color: dark ? AppColors.darkGrey : AppColors.grey,
                ),
              ),
              child: Column(
                children: [
                  _buildNumericSettingItem(
                    context,
                    title: txt.maxImagesPerPlace,
                    value: controller.settings.value.maxPlaceImages,
                    onUpdate: (val) =>
                        controller.updateNumericSetting('maxPlaceImages', val),
                  ),
                  const Divider(),
                  _buildNumericSettingItem(
                    context,
                    title: txt.maxVideosPerPlace,
                    value: controller.settings.value.maxPlaceVideos,
                    onUpdate: (val) =>
                        controller.updateNumericSetting('maxPlaceVideos', val),
                  ),
                  const Divider(),
                  _buildNumericSettingItem(
                    context,
                    title: txt.maxImagesPerPost,
                    value: controller.settings.value.maxPostImages,
                    onUpdate: (val) =>
                        controller.updateNumericSetting('maxPostImages', val),
                  ),
                  const Divider(),
                  _buildNumericSettingItem(
                    context,
                    title: txt.maxVideosPerPost,
                    value: controller.settings.value.maxPostVideos,
                    onUpdate: (val) =>
                        controller.updateNumericSetting('maxPostVideos', val),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSizes.spaceBtwSections),

            // Last Updated Info
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: dark
                    ? AppColors.darkContainer
                    : AppColors.lightContainer,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                border: Border.all(
                  color: dark ? AppColors.darkGrey : AppColors.grey,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Iconsax.clock, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text(
                        txt.lastUpdated,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    AppHelperFunctions.getFormattedDate(
                      controller.settings.value.updatedAt,
                    ),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Iconsax.user, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          txt.lastUpdatedBy(
                            controller.settings.value.updatedBy,
                          ),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600], fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildSettingCard(
    BuildContext context,
    bool dark, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkContainer : AppColors.lightContainer,
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        border: Border.all(
          color: value
              ? color.withValues(alpha: 0.5)
              : (dark ? AppColors.darkGrey : AppColors.grey),
          width: value ? 2 : 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeThumbColor: color),
        ],
      ),
    );
  }

  Widget _buildVersionCard(
    BuildContext context,
    bool dark,
    SystemSettingsController controller,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkContainer : AppColors.lightContainer,
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        border: Border.all(color: dark ? AppColors.darkGrey : AppColors.grey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.purple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Iconsax.mobile,
                  color: Colors.purple,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      txt.minimumAppVersion,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      txt.minAppVersionSubtitle,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  txt.currentVersion(controller.settings.value.minAppVersion),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryColor,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _showVersionDialog(context, controller),
                icon: const Icon(Iconsax.edit, size: 16),
                label: Text(txt.update),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showVersionDialog(
    BuildContext context,
    SystemSettingsController controller,
  ) {
    final versionController = TextEditingController(
      text: controller.settings.value.minAppVersion,
    );

    Get.defaultDialog(
      title: txt.updateMinVersionTitle,
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TextField(
          controller: versionController,
          decoration: InputDecoration(
            labelText: txt.version,
            hintText: 'e.g. 1.0.0',
          ),
        ),
      ),
      textConfirm: txt.update,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      onConfirm: () {
        controller.updateMinAppVersion(versionController.text.trim());
        Get.back();
      },
    );
  }

  Widget _buildNumericSettingItem(
    BuildContext context, {
    required String title,
    required int value,
    required Function(int) onUpdate,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.bodyLarge),
          ),
          Row(
            children: [
              IconButton(
                onPressed: value > 0 ? () => onUpdate(value - 1) : null,
                icon: const Icon(Icons.remove_circle_outline, size: 20),
                color: Colors.red,
              ),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text(
                  value.toString(),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onUpdate(value + 1),
                icon: const Icon(Icons.add_circle_outline, size: 20),
                color: AppColors.primaryColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
