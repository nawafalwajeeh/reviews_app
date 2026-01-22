import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/personalization/screens/profile/profile.dart';
import 'package:reviews_app/features/review/screens/search/search.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import 'search_container.dart';

class CustomSearchFieldWithUserAvatar extends StatelessWidget {
  const CustomSearchFieldWithUserAvatar({
    super.key,
  });


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.defaultSpace,
      ),
      child: Row(
        children: [
          // User Avatar
          if (Get.isRegistered<UserController>())
            Obx(() {
              final user = UserController.instance.user.value;
              return GestureDetector(
                // onTap: () => Get.toNamed('/profile'),
                onTap: () => Get.to(() => ProfileScreen()),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(
                        alpha: 0.5,
                      ),
                      width: 1.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 24,
                    backgroundColor: AppColors.primaryColor,
                    backgroundImage:
                        user.profilePicture.isNotEmpty
                        ? CachedNetworkImageProvider(
                            user.profilePicture,
                          )
                        : null,
                    child: user.profilePicture.isEmpty
                        ? const Icon(
                            Icons.person,
                            size: 24,
                            color: Colors.white,
                          )
                        : null,
                  ),
                ),
              );
            }),
    
          const SizedBox(width: AppSizes.spaceBtwItems),
    
          Expanded(
            child: AppSearchContainer(
              text: txt.searchPlaces,
              padding: EdgeInsets.zero,
              onTap: () => Get.to(() => SearchScreen()),
            ),
          ),
        ],
      ),
    );
  }
}