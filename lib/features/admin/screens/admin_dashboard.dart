import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/shimmers/shimmer_effect.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/primary_header_container.dart';
import 'package:reviews_app/features/admin/screens/admin_search_screen.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/features/admin/controllers/admin_controller.dart';
import 'package:reviews_app/features/admin/screens/activity_log_screen.dart';
import 'package:reviews_app/features/admin/screens/broadcast_notification_screen.dart';
import 'package:reviews_app/features/admin/screens/category_management_screen.dart';
import 'package:reviews_app/features/admin/screens/anonymous_users_screen.dart';
import 'package:reviews_app/features/admin/screens/content_management_screen.dart';
import 'package:reviews_app/features/admin/screens/reported_content_screen.dart';
import 'package:reviews_app/features/admin/screens/system_settings_screen.dart';
import 'package:reviews_app/features/admin/screens/user_management_screen.dart';
import 'package:reviews_app/features/admin/screens/selective_notification_screen.dart';
import 'package:reviews_app/utils/migrations/content_visibility_migration.dart';
import 'package:reviews_app/features/admin/screens/widgets/admin_analytics_widgets.dart';

import '../../../common/widgets/images/circular_image.dart';
import '../../personalization/controllers/user_controller.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            AppPrimaryHeaderContainer(
              child: Column(
                children: [
                  // CustomAppBar(
                  //   showBackArrow: false,
                  //   title: const SizedBox.shrink(),
                  // ),
                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Admin Profile Header (Centered & Professional)
                  Obx(() {
                    final userController = Get.put(UserController());
                    final user = userController.user.value;
                    final adminController = Get.put(AdminController());

                    // Role Translation Helper
                    String getRoleTitle(String role) {
                      switch (role) {
                        case 'superAdmin':
                          return loc.role_superAdmin;
                        case 'admin':
                          return loc.role_admin;
                        default:
                          return loc.role_user;
                      }
                    }

                    return Column(
                      children: [
                        // Avatar with Glow & Ring
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.2),
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 15,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(100),
                            child: AppCircularImage(
                              image: user.profilePicture,
                              width: 80,
                              height: 80,
                              isNetworkImage: user.profilePicture.isNotEmpty,
                              padding: 0,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),

                        // Name
                        Text(
                          user.fullName.isNotEmpty ? user.fullName : loc.admin,
                          style: Theme.of(context).textTheme.headlineSmall!
                              .apply(
                                color: AppColors.white,
                                fontWeightDelta: 2,
                              ),
                        ),
                        const SizedBox(height: 4),

                        // Role Tag (Glassmorphism Style)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                getRoleTitle(user.role).toUpperCase(),
                                style: Theme.of(context).textTheme.labelSmall!
                                    .apply(
                                      color: AppColors.white,
                                      letterSpacingDelta: 1,
                                    ),
                              ),
                              Text(
                                // getRoleTitle(user.role).toUpperCase(),
                                user.role,
                                style: Theme.of(context).textTheme.labelSmall!
                                    .apply(
                                      color: AppColors.white,
                                      letterSpacingDelta: 1,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        // const SizedBox(height: AppSizes.md),

                        // Live Status Badge
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.greenAccent[400],
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.greenAccent.withValues(
                                      alpha: 0.5,
                                    ),
                                    blurRadius: 5,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                            // const SizedBox(width: 8),
                            // Text(
                            //   loc.liveStatus,
                            //   style: const TextStyle(
                            //     color: Colors.white70,
                            //     fontSize: 10,
                            //     fontWeight: FontWeight.bold,
                            //     letterSpacing: 1,
                            //   ),
                            // ),
                            const SizedBox(width: 8),
                            Text(
                              AppHelperFunctions.getFormattedDate(
                                adminController.lastUpdated.value,
                                format: 'HH:mm:ss',
                              ),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () {
                                AppHelperFunctions.triggerHapticFeedback();
                                adminController.refreshStats();
                              },
                              icon: const Icon(
                                Iconsax.refresh,
                                color: Colors.white70,
                                size: 14,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      ],
                    );
                  }),
                  // const SizedBox(height: AppSizes.spaceBtwSections),

                  // Global Search Bar (High-End Pro Glassmorphism)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.defaultSpace,
                    ),
                    child: GestureDetector(
                      onTap: () => Get.to(() => const AdminSearchScreen()),
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.2),
                              ),
                            ),
                            child: AbsorbPointer(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: loc.globalAdminSearchHint,
                                  hintStyle: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 14,
                                  ),
                                  prefixIcon: const Icon(
                                    Iconsax.search_normal,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  filled: true,
                                  fillColor: Colors.transparent,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                ),
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),
                ],
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 4-Column Grid for Stats (Tighter Pro Layout)
                  Obx(() {
                    final controller = Get.put(AdminController());
                    if (controller.isLoading.value) {
                      return Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: AppShimmerEffect(
                                  width: double.infinity,
                                  height: 100,
                                ),
                              ),
                              const SizedBox(width: AppSizes.md),
                              Expanded(
                                child: AppShimmerEffect(
                                  width: double.infinity,
                                  height: 100,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.md),
                          Row(
                            children: [
                              Expanded(
                                child: AppShimmerEffect(
                                  width: double.infinity,
                                  height: 100,
                                ),
                              ),
                              const SizedBox(width: AppSizes.md),
                              Expanded(
                                child: AppShimmerEffect(
                                  width: double.infinity,
                                  height: 100,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context,
                                controller.authenticatedUsers.value.toString(),
                                loc.authUsers,
                                Iconsax.user_tick,
                                Colors.green,
                              ),
                            ),
                            const SizedBox(width: AppSizes.sm),
                            Expanded(
                              child: _buildStatCard(
                                context,
                                controller.anonymousUsers.value.toString(),
                                loc.guests,
                                Iconsax.user_search,
                                Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context,
                                controller.totalPlaces.value.toString(),
                                loc.totalPlaces,
                                Iconsax.map,
                                Colors.blue,
                              ),
                            ),
                            const SizedBox(width: AppSizes.sm),
                            Expanded(
                              child: _buildStatCard(
                                context,
                                controller.totalCategories.value.toString(),
                                loc.categories,
                                Iconsax.category,
                                Colors.purple,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                context,
                                controller.totalPosts.value.toString(),
                                loc.navigationPosts,
                                Iconsax.document_text,
                                Colors.blue,
                              ),
                            ),
                            const SizedBox(width: AppSizes.md),
                            const Spacer(),
                          ],
                        ),
                      ],
                    );
                  }),

                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Pro Analytics Section (Unified View)
                  const AdminAnalyticsSection(),

                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Menu Items
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.category,
                    title: loc.categoryManagement,
                    subtitle: loc.manageAppCategories,
                    color: Colors.orange,
                    onTap: () => Get.to(() => const CategoryManagementScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.document_text,
                    title: loc.contentManagement,
                    subtitle: loc.managePostsAndPlaces,
                    color: Colors.blue,
                    onTap: () => Get.to(() => const ContentManagementScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.activity,
                    title: loc.realTimeLogs,
                    subtitle: loc.viewAppActivityLogs,
                    color: Colors.green,
                    onTap: () => Get.to(() => const ActivityLogScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.profile_2user,
                    title: loc.userManagement,
                    subtitle: loc.manageUserAccountsAndRoles,
                    color: Colors.purple,
                    onTap: () => Get.to(() => const UserManagementScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.user_tag,
                    title: loc.anonymousUsers,
                    subtitle: loc.manageGuestAccounts,
                    color: Colors.blueGrey,
                    onTap: () => Get.to(() => const AnonymousUsersScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.notification,
                    title: loc.broadcastNotification,
                    subtitle: loc.sendToAllUsers,
                    color: Colors.orangeAccent,
                    onTap: () =>
                        Get.to(() => const BroadcastNotificationScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.user_tick,
                    title: loc.selectiveNotification,
                    subtitle: loc.sendToSelectedUsers,
                    color: Colors.deepOrange,
                    onTap: () =>
                        Get.to(() => const SelectiveNotificationScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.warning_2,
                    title: loc.reportedContent,
                    subtitle: loc.activeReports,
                    color: Colors.redAccent,
                    onTap: () => Get.to(() => const ReportedContentScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  _buildAdminMenuTile(
                    context,
                    icon: Iconsax.setting,
                    title: loc.systemSettings,
                    subtitle: loc.manageAppWideSettings,
                    color: Colors.blueAccent,
                    onTap: () => Get.to(() => const SystemSettingsScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  // _buildAdminMenuTile(
                  //   context,
                  //   icon: Iconsax.data,
                  //   title: loc.databaseMigration,
                  //   subtitle: loc.updateUsersNewFields,
                  //   color: Colors.indigo,
                  //   onTap: () => Get.to(() => const MigrationScreen()),
                  // ),
                  // const SizedBox(height: AppSizes.spaceBtwItems),
                  // _buildAdminMenuTile(
                  //   context,
                  //   icon: Iconsax.refresh,
                  //   title: loc.syncContentVisibility,
                  //   subtitle: loc.updateAllContentVisibility,
                  //   color: Colors.teal,
                  //   onTap: () => _confirmSyncVisibility(context, loc),
                  // ),
                  // const SizedBox(height: AppSizes.spaceBtwSections),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmSyncVisibility(BuildContext context, AppLocalizations loc) {
    Get.defaultDialog(
      title: loc.syncContentVisibility,
      middleText: loc.syncContentVisibilityConfirm,
      textConfirm: loc.syncNow,
      textCancel: loc.cancel,
      confirmTextColor: Colors.white,
      onConfirm: () async {
        Get.back();
        try {
          await ContentVisibilityMigration.migrateAllContent();
          AppHelperFunctions.showSnackBar(loc.contentVisibilitySynced);
        } catch (e) {
          AppHelperFunctions.showSnackBar('Migration failed: $e');
        }
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    final dark = AppHelperFunctions.isDarkMode(context);
    return Container(
      padding: const EdgeInsets.all(AppSizes.sm),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkContainer : AppColors.lightContainer,
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: AppSizes.xs),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall!.apply(color: color, fontWeightDelta: 2),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildAdminMenuTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final dark = AppHelperFunctions.isDarkMode(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: dark ? AppColors.darkContainer : AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.borderRadiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: AppSizes.spaceBtwItems),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleLarge),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            const Icon(Iconsax.arrow_right_3, size: 18),
          ],
        ),
      ),
    );
  }
}
