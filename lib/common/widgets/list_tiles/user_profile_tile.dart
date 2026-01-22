import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/icons/circular_icon.dart';
import 'package:reviews_app/common/widgets/images/circular_image.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/image_strings.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import '../../../features/personalization/controllers/user_controller.dart';
import '../../../localization/app_localizations.dart';
import '../shimmers/shimmer_effect.dart';

class UserProfileTile extends StatelessWidget {
  const UserProfileTile({
    super.key,
    this.imageUrl = AppImages.user,
    this.userName = '',
    this.email = '',
    this.onTap,
  });
  final String imageUrl, userName;
  final String email;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;

    return Obx(() {
      final networkImage = controller.user.value.profilePicture;
      final isNetwork =
          networkImage.isNotEmpty && networkImage.startsWith('http');
      final image = isNetwork ? networkImage : AppImages.user;

      return ListTile(
        leading: controller.profileLoading.value
            ? const AppShimmerEffect(width: 50, height: 50, radius: 50)
            // : AppCircularImage(
            //     isNetworkImage: isNetwork,
            //     image: image,
            //     height: 50,
            //     width: 50,
            //     padding: 0,
            //   ),
            : GestureDetector(
                onTap: () {
                  if (image.isNotEmpty) {
                    Get.dialog(
                      Dialog(
                        backgroundColor: Colors.transparent,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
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
                                    color: Colors.black.withValues(alpha: 0.5),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: image,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(AppImages.user),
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
                // child: AppCircularImage(
                //   width: 50,
                //   height: 50,
                //   isNetworkImage: networkImage.isNotEmpty,
                //   image: image,
                // ),
                child: Hero(
                  tag: 'user_profile_pic',
                  child: AppCircularImage(
                    isNetworkImage: isNetwork,
                    image: image,
                    height: 50,
                    width: 50,
                    padding: 0,
                  ),
                ),
              ),
        title: Text(
          controller.user.value.fullName.isNotEmpty
              ? controller.user.value.fullName
              : AppLocalizations.of(context).guestUser,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.apply(color: AppColors.white),
        ),
        subtitle: Text(
          controller.user.value.email.isNotEmpty
              ? controller.user.value.email
              : AppLocalizations.of(context).guestEmail,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.apply(color: AppColors.white),
        ),
        trailing: AppCircularIcon(
          backgroundColor: Colors.transparent,
          size: AppSizes.iconMd,
          icon: Iconsax.edit,
          color: AppColors.white,
          onPressed: onTap,
        ),
      );
    });
  }
}
