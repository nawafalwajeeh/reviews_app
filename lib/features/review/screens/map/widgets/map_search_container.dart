import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import '../../../../../utils/helpers/helper_functions.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';

class MapSearchContainer extends StatelessWidget {
  final String text;
  final Function(String) onChanged;
  final VoidCallback onVoiceSearch;
  final VoidCallback? onClear;
  final bool isListening;
  final TextEditingController? controller;

  const MapSearchContainer({
    super.key,
    required this.text,
    required this.onChanged,
    required this.onVoiceSearch,
    this.onClear,
    required this.isListening,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        // User Avatar (Beside search bar)
        if (Get.isRegistered<UserController>())
          Obx(() {
            final user = UserController.instance.user.value;
            return GestureDetector(
              onTap: () => Get.toNamed('/profile'),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                ),
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primaryColor,
                  backgroundImage: user.profilePicture.isNotEmpty
                      ? CachedNetworkImageProvider(user.profilePicture)
                      : null,
                  child: user.profilePicture.isEmpty
                      ? const Icon(Icons.person, size: 22, color: Colors.white)
                      : null,
                ),
              ),
            );
          }),
        const SizedBox(width: 12),

        /// Search Field
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: dark ? AppColors.darkerGrey : AppColors.white,
              borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
              boxShadow: [
                BoxShadow(
                  color: dark
                      ? Colors.black.withValues(alpha: 0.3)
                      : AppColors.darkGrey.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: TextFormField(
              controller: controller,
              onChanged: onChanged,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: dark ? AppColors.white : AppColors.black,
              ),
              decoration: InputDecoration(
                hintText: text,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                ),
                labelText: text,
                labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                ),
                border: InputBorder.none,
                prefixIcon: const Icon(Iconsax.search_normal),
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (controller != null)
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: controller!,
                        builder: (context, value, child) {
                          if (value.text.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            icon: Icon(
                              Iconsax.close_circle,
                              color: dark ? AppColors.light : AppColors.dark,
                            ),
                            onPressed: onClear,
                          );
                        },
                      ),
                    IconButton(
                      icon: Icon(
                        isListening
                            ? Iconsax.microphone_slash
                            : Iconsax.microphone,
                        color: isListening
                            ? AppColors.error
                            : AppHelperFunctions.isDarkMode(context)
                            ? AppColors.white
                            : AppColors.primaryColor,
                      ),
                      onPressed: onVoiceSearch,
                    ),
                  ],
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSizes.sm,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
