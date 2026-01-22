import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/images/circular_image.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

class BlockedUsersScreen extends StatelessWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;
    // Trigger a fresh fetch when entering the screen
    controller.fetchBlockedUserDetails();

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          AppLocalizations.of(context).blockedUsers,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Obx(() {
        if (controller.blockedUserProfiles.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Iconsax.user_cirlce_add,
                  size: 100,
                  color: AppColors.darkGrey,
                ),
                const SizedBox(height: AppSizes.spaceBtwItems),
                Text(
                  AppLocalizations.of(context).noBlockedUsers,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          itemCount: controller.blockedUserProfiles.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppSizes.spaceBtwItems),
          itemBuilder: (context, index) {
            final user = controller.blockedUserProfiles[index];
            return Container(
              decoration: BoxDecoration(
                color: AppHelperFunctions.isDarkMode(context)
                    ? AppColors.darkContainer
                    : AppColors.lightContainer,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                border: Border.all(
                  color: AppHelperFunctions.isDarkMode(context)
                      ? AppColors.darkGrey
                      : AppColors.grey,
                ),
              ),
              child: ListTile(
                leading: AppCircularImage(
                  image: user.profilePicture,
                  isNetworkImage: true,
                  width: 50,
                  height: 50,
                  padding: 0,
                ),
                title: Text(
                  user.fullName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  '@${user.userName}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                trailing: IconButton(
                  onPressed: () {
                    if (user.id != null) {
                      _showUnblockDialog(context, user.id!);
                    }
                  },
                  icon: const Icon(Iconsax.user_minus, color: Colors.red),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  void _showUnblockDialog(BuildContext context, String userId) {
    Get.defaultDialog(
      title: AppLocalizations.of(context).unblockConfirm,
      middleText: '',
      backgroundColor: AppHelperFunctions.isDarkMode(context)
          ? AppColors.darkerGrey
          : AppColors.white,
      titleStyle: Theme.of(context).textTheme.headlineSmall,
      contentPadding: const EdgeInsets.all(AppSizes.md),
      confirm: ElevatedButton(
        onPressed: () {
          UserController.instance.unblockUser(userId);
          Get.back();
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          side: BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
          child: Text(
            AppLocalizations.of(context).submit,
          ), // "Submit" / "Unblock"
        ),
      ),
      cancel: OutlinedButton(
        onPressed: () => Get.back(),
        child: Text(AppLocalizations.of(context).cancel),
      ),
    );
  }
}
