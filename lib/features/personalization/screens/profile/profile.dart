import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/images/circular_image.dart';
import 'package:reviews_app/common/widgets/shimmers/shimmer_effect.dart';
import 'package:reviews_app/common/widgets/texts/section_heading.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_dob.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_gender.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/change_phone_number.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/profile_menu.dart';
import 'package:reviews_app/features/personalization/screens/profile/widgets/profile_list_sheet.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../features/chat/screens/chat_list_screen.dart';
import 'package:reviews_app/utils/constants/image_strings.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import '../../../../localization/app_localizations.dart'
    show AppLocalizations, txt;
import '../../../../utils/popups/loaders.dart';
import '../../controllers/user_controller.dart';
import 'widgets/change_name.dart';
import 'widgets/change_username.dart';
import 'widgets/change_bio.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../common/widgets/animations/fade_in_slide.dart';
import '../../../../common/widgets/containers/glass_container.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          // 'Profile',
          AppLocalizations.of(context).profile,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ),

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            /// -- Premium Header with Glassmorphism
            Stack(
              children: [
                // Background Gradient or Image could go here
                Container(
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.1),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(top: AppSizes.defaultSpace),
                  child: FadeInSlide(
                    duration: const Duration(milliseconds: 800),
                    child: GlassContainer(
                      margin: const EdgeInsets.symmetric(
                        horizontal: AppSizes.defaultSpace,
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSizes.md,
                      ),
                      opacity: 0.1,
                      blur: 15,
                      child: Column(
                        children: [
                          /// Profile Picture
                          Obx(() {
                            final networkImage =
                                controller.user.value.profilePicture;
                            final isNetwork =
                                networkImage.isNotEmpty &&
                                networkImage.startsWith('http');
                            final image = isNetwork
                                ? networkImage
                                : AppImages.user;

                            return controller.imageUploading.value
                                ? const AppShimmerEffect(
                                    width: 88,
                                    height: 88,
                                    radius: 88,
                                  )
                                : GestureDetector(
                                    onTap: () {
                                      if (image.isNotEmpty) {
                                        Get.dialog(
                                          Dialog(
                                            backgroundColor: Colors.transparent,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Hero(
                                                  tag:
                                                      'user_profile_pic_expanded',
                                                  child: Container(
                                                    width: 320,
                                                    height: 320,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      border: Border.all(
                                                        color: Colors.white,
                                                        width: 4,
                                                      ),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: Colors.black
                                                              .withValues(
                                                                alpha: 0.5,
                                                              ),
                                                          blurRadius: 20,
                                                          spreadRadius: 5,
                                                        ),
                                                      ],
                                                    ),
                                                    child: ClipOval(
                                                      child: CachedNetworkImage(
                                                        imageUrl: image,
                                                        fit: BoxFit.cover,
                                                        placeholder:
                                                            (
                                                              context,
                                                              url,
                                                            ) => const Center(
                                                              child:
                                                                  CircularProgressIndicator(),
                                                            ),
                                                        errorWidget:
                                                            (
                                                              context,
                                                              url,
                                                              error,
                                                            ) => Image.asset(
                                                              AppImages.user,
                                                            ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 20),
                                                IconButton(
                                                  onPressed: () => Get.back(),
                                                  icon: const Icon(
                                                    Icons.close,
                                                    color: Colors.white,
                                                    size: 32,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    child: Hero(
                                      tag: 'user_profile_pic',
                                      child: AppCircularImage(
                                        width: 80,
                                        height: 80,
                                        isNetworkImage: networkImage.isNotEmpty,
                                        image: image,
                                      ),
                                    ),
                                  );
                          }),
                          TextButton(
                            onPressed: () =>
                                controller.uploadUserProfilePicture(),
                            child: Text(
                              AppLocalizations.of(context).changeProfilePicture,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),

                          // Profile Stats (Move inside Glass for better look)
                          Obx(
                            () => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildStatItem(
                                  context,
                                  AppLocalizations.of(context).followers,
                                  controller.followersCount.value,
                                  () => Get.bottomSheet(
                                    ProfileListSheet(
                                      type: ProfileListType.followers,
                                      userId: AuthenticationRepository
                                          .instance
                                          .getUserID,
                                      title: AppLocalizations.of(
                                        context,
                                      ).followers,
                                    ),
                                    isScrollControlled: true,
                                  ),
                                ),
                                _buildStatItem(
                                  context,
                                  AppLocalizations.of(context).following,
                                  controller.followingCount.value,
                                  () => Get.bottomSheet(
                                    ProfileListSheet(
                                      type: ProfileListType.following,
                                      userId: AuthenticationRepository
                                          .instance
                                          .getUserID,
                                      title: AppLocalizations.of(
                                        context,
                                      ).following,
                                    ),
                                    isScrollControlled: true,
                                  ),
                                ),
                                _buildStatItem(
                                  context,
                                  AppLocalizations.of(context).places,
                                  controller.placesCount.value,
                                  () => Get.bottomSheet(
                                    ProfileListSheet(
                                      type: ProfileListType.places,
                                      userId: AuthenticationRepository
                                          .instance
                                          .getUserID,
                                      title: AppLocalizations.of(
                                        context,
                                      ).places,
                                    ),
                                    isScrollControlled: true,
                                  ),
                                ),
                                _buildStatItem(
                                  context,
                                  AppLocalizations.of(context).posts,
                                  controller.postsCount.value,
                                  () => Get.bottomSheet(
                                    ProfileListSheet(
                                      type: ProfileListType.posts,
                                      userId: AuthenticationRepository
                                          .instance
                                          .getUserID,
                                      title: AppLocalizations.of(context).posts,
                                    ),
                                    isScrollControlled: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Column(
                children: [
                  const Divider(),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  /// Heading Profile Info
                  FadeInSlide(
                    delay: const Duration(milliseconds: 200),
                    child: AppSectionHeading(
                      title: AppLocalizations.of(context).profileInformation,
                      showActionButton: false,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  FadeInSlide(
                    delay: const Duration(milliseconds: 300),
                    child: Column(
                      children: [
                        Obx(() {
                          return AppProfileMenu(
                            title: AppLocalizations.of(context).name,
                            value: controller.user.value.fullName,
                            onPressed: () => Get.to(() => const ChangeName()),
                          );
                        }),
                        Obx(
                          () => AppProfileMenu(
                            title: AppLocalizations.of(context).username,
                            value: controller.user.value.userName,
                            onPressed: () =>
                                Get.to(() => const ChangeUsername()),
                          ),
                        ),
                        Obx(
                          () => AppProfileMenu(
                            title: AppLocalizations.of(context).bio,
                            value: controller.user.value.bio.isNotEmpty
                                ? controller.user.value.bio
                                : AppLocalizations.of(context).clickToAddBio,
                            onPressed: () => Get.to(() => const ChangeBio()),
                          ),
                        ),
                        AppProfileMenu(
                          title: txt.myChats,
                          value: txt.viewConversations,
                          onPressed: () => Get.to(() => const ChatListScreen()),
                          icon: Iconsax.message,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSizes.spaceBtwItems),

                  const SizedBox(height: AppSizes.spaceBtwItems / 2),
                  const Divider(),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  /// Heading Personal Info
                  FadeInSlide(
                    delay: const Duration(milliseconds: 400),
                    child: AppSectionHeading(
                      title: AppLocalizations.of(context).personalInformation,
                      showActionButton: false,
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  FadeInSlide(
                    delay: const Duration(milliseconds: 500),
                    child: Column(
                      children: [
                        AppProfileMenu(
                          title: AppLocalizations.of(context).userId,
                          value: controller.user.value.id ?? '',
                          isArrowIcon: false,
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(
                                text: controller.user.value.id ?? '',
                              ),
                            );
                            AppLoaders.successSnackBar(
                              title: AppLocalizations.of(context).copied,
                              message: AppLocalizations.of(
                                context,
                              ).userIdCopied,
                            );
                          },
                          icon: Iconsax.copy,
                        ),
                        Obx(() {
                          final userEmail = controller.user.value.email;
                          return AppProfileMenu(
                            title: AppLocalizations.of(context).email,
                            value: userEmail,
                            isArrowIcon: false,
                            onPressed: () {
                              if (userEmail.isNotEmpty) {
                                Clipboard.setData(
                                  ClipboardData(text: userEmail),
                                );
                                AppLoaders.successSnackBar(
                                  title: AppLocalizations.of(context).copied,
                                  message: AppLocalizations.of(context).copied,
                                );
                              }
                            },
                            icon: Iconsax.copy,
                          );
                        }),
                        Obx(
                          () => AppProfileMenu(
                            title: AppLocalizations.of(context).phoneNumber,
                            value: controller.user.value.phoneNumber,
                            onPressed: () => Get.to(() => const ChangePhone()),
                          ),
                        ),
                        Obx(
                          () => AppProfileMenu(
                            title: AppLocalizations.of(context).gender,
                            value: controller.user.value.gender.toString(),
                            onPressed: () => Get.to(() => const ChangeGender()),
                          ),
                        ),
                        Obx(
                          () => AppProfileMenu(
                            title: AppLocalizations.of(context).dateOfBirth,
                            value: controller.user.value.birthDate != null
                                ? '${controller.user.value.birthDate!.day}/${controller.user.value.birthDate!.month}/${controller.user.value.birthDate!.year}'
                                : AppLocalizations.of(context).notSet,
                            onPressed: () =>
                                Get.to(() => const ChangeBirthDate()),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  FadeInSlide(
                    delay: const Duration(milliseconds: 600),
                    child: Center(
                      child: TextButton(
                        onPressed: () => controller.deleteAccountWarningPopup(),
                        child: Text(
                          AppLocalizations.of(context).closeAccount,
                          style: const TextStyle(color: Colors.red),
                        ),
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

  Widget _buildStatItem(
    BuildContext context,
    String label,
    int count,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 4),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}
