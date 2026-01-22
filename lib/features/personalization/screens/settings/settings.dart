import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/primary_header_container.dart';
import 'package:reviews_app/common/widgets/list_tiles/settings_menu_tile.dart';
import 'package:reviews_app/common/widgets/list_tiles/user_profile_tile.dart';
import 'package:reviews_app/common/widgets/texts/section_heading.dart';
import 'package:reviews_app/features/personalization/controllers/settings_controller.dart';
import 'package:reviews_app/features/personalization/screens/profile/profile.dart';
import 'package:reviews_app/features/personalization/screens/settings/about_us.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../localization/app_localizations.dart';
import '../../controllers/user_controller.dart';
import 'widgets/language_switch.dart';
import 'widgets/settings_data.dart';
import 'package:reviews_app/features/admin/screens/admin_dashboard.dart';
import '../../../../common/widgets/containers/glass_container.dart';
import '../../../../common/widgets/animations/fade_in_slide.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SettingsController.instance;

    return Scaffold(
      body: SingleChildScrollView(
        // physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            /// Header
            AppPrimaryHeaderContainer(
              child: Column(
                children: [
                  /// AppBar
                  CustomAppBar(
                    title: Text(
                      // 'Account',
                      AppLocalizations.of(context).account,
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.apply(color: AppColors.white),
                    ),
                  ),

                  /// User Profile Card
                  UserProfileTile(
                    onTap: () => Get.to(() => const ProfileScreen()),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),
                ],
              ),
            ),

            /// Body
            Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Column(
                children: [
                  /// Account Settings
                  FadeInSlide(
                    duration: const Duration(milliseconds: 600),
                    child: Column(
                      children: [
                        AppSectionHeading(
                          title: AppLocalizations.of(context).accountSettings,
                          showActionButton: false,
                        ),
                        // Admin Panel Link
                        Obx(() {
                          final userController =
                              Get.find<
                                UserController
                              >(); // Or UserController.instance
                          if (userController.user.value.isAdmin ||
                              userController.user.value.role == 'admin' ||
                              userController.user.value.role == 'superAdmin') {
                            return Column(
                              children: [
                                const SizedBox(height: AppSizes.spaceBtwItems),
                                GlassContainer(
                                  padding: const EdgeInsets.all(AppSizes.sm),
                                  opacity: 0.05,
                                  blur: 10,
                                  child: SettingsMenuTile(
                                    icon: Iconsax.security_safe,
                                    title: AppLocalizations.of(
                                      context,
                                    ).adminPanel,
                                    subTitle: AppLocalizations.of(
                                      context,
                                    ).dashboard,
                                    onTap: () => Get.to(
                                      () => const AdminDashboardScreen(),
                                    ),
                                    trailing: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 16,
                                      color: AppColors.primaryColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: AppSizes.spaceBtwItems),
                              ],
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        GlassContainer(
                          padding: const EdgeInsets.all(AppSizes.sm),
                          opacity: 0.05,
                          blur: 10,
                          child: Column(
                            children: [
                              ...accountSettings(context).map(
                                (tile) => SettingsMenuTile(
                                  icon: tile.icon,
                                  title: tile.title,
                                  subTitle: tile.subTitle,
                                  onTap: tile.onTap,
                                  trailing: tile.trailing,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSizes.spaceBtwSections),

                  /// App Settings
                  FadeInSlide(
                    delay: const Duration(milliseconds: 200),
                    duration: const Duration(milliseconds: 600),
                    child: Column(
                      children: [
                        AppSectionHeading(
                          title: AppLocalizations.of(context).appSettings,
                          showActionButton: false,
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        GlassContainer(
                          padding: const EdgeInsets.all(AppSizes.sm),
                          opacity: 0.05,
                          blur: 10,
                          child: Column(
                            children: [
                              ...appSettings(context, controller).map(
                                (tile) => SettingsMenuTile(
                                  icon: tile.icon,
                                  title: tile.title,
                                  subTitle: tile.subTitle,
                                  onTap: tile.onTap,
                                  trailing: tile.trailing,
                                ),
                              ),
                              // Special case for Dark/Light mode switch
                              Obx(
                                () => SettingsMenuTile(
                                  icon: controller.themeMode == ThemeMode.dark
                                      ? Iconsax.moon
                                      : Iconsax.sun,
                                  title: controller.themeMode == ThemeMode.dark
                                      ? AppLocalizations.of(context).darkMode
                                      : AppLocalizations.of(context).lightMode,
                                  subTitle: AppLocalizations.of(
                                    context,
                                  ).switchTheme,
                                  trailing: Switch(
                                    value: ThemeMode.system == ThemeMode.dark
                                        ? true
                                        : controller.themeMode ==
                                              ThemeMode.dark,
                                    onChanged: (value) =>
                                        controller.toggleTheme(
                                          value
                                              ? ThemeMode.dark
                                              : ThemeMode.light,
                                        ),
                                  ),
                                ),
                              ),

                              /// Change Language Dropdown
                              const LanguageSwitchWidget(),

                              /// About Us
                              SettingsMenuTile(
                                icon: Iconsax.info_circle,
                                title: Get.locale?.languageCode == 'ar'
                                    ? 'عن التطبيق'
                                    : 'About Us',
                                subTitle: Get.locale?.languageCode == 'ar'
                                    ? 'تعرف على هوية التطبيق ومميزاته'
                                    : 'Learn more about our app and its benefits',
                                onTap: () =>
                                    Get.to(() => const AboutUsScreen()),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// Logout button
                  const SizedBox(height: AppSizes.spaceBtwSections),
                  FadeInSlide(
                    delay: const Duration(milliseconds: 400),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () =>
                            AuthenticationRepository.instance.logout(),
                        child: Text(AppLocalizations.of(context).logout),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
