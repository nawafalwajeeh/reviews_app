import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/features/authentication/screens/login/login.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

class AppGuestInterceptor {
  /// Show a professional sign-in prompt for guest users
  static void showSignInPrompt() {
    final txt = AppLocalizations.of(Get.context!);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? AppColors.dark : AppColors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppSizes.cardRadiusLg),
            topRight: Radius.circular(AppSizes.cardRadiusLg),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar for BottomSheet
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const Icon(
              Iconsax.user_square,
              size: 80,
              color: AppColors.primaryColor,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),

            Text(
              txt.signInRequired,
              style: Theme.of(Get.context!).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.sm),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: Text(
                txt.signInMessage,
                style: Theme.of(
                  Get.context!,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Sign In Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Get.back(); // Close bottom sheet
                  Get.to(() => const LoginScreen());
                },
                child: Text(txt.signIn),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),

            // Cancel Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                child: Text(txt.cancel),
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
        ),
      ),
      isScrollControlled: true,
      enterBottomSheetDuration: const Duration(milliseconds: 300),
      exitBottomSheetDuration: const Duration(milliseconds: 200),
    );
  }

  /// Show a professional restriction/informative prompt
  static void showRestrictionPrompt({
    required String title,
    required String message,
  }) {
    final txt = AppLocalizations.of(Get.context!);

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        decoration: BoxDecoration(
          color: Get.isDarkMode ? AppColors.dark : AppColors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppSizes.cardRadiusLg),
            topRight: Radius.circular(AppSizes.cardRadiusLg),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar for BottomSheet
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.grey,
                borderRadius: BorderRadius.circular(10),
              ),
            ),

            const Icon(
              Iconsax.forbidden_2,
              size: 80,
              color: AppColors.primaryColor,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),

            Text(
              title,
              style: Theme.of(Get.context!).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.sm),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: Text(
                message,
                style: Theme.of(
                  Get.context!,
                ).textTheme.bodyMedium?.copyWith(color: AppColors.darkGrey),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Understand Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Get.back(),
                child: Text(txt.understand),
              ),
            ),
            const SizedBox(height: AppSizes.md),
          ],
        ),
      ),
      isScrollControlled: true,
      enterBottomSheetDuration: const Duration(milliseconds: 300),
      exitBottomSheetDuration: const Duration(milliseconds: 200),
    );
  }
}
