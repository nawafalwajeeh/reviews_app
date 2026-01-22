// screens/add_new_place_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import '../../../../localization/app_localizations.dart';
import '../../controllers/place_controller.dart';
import '../../controllers/subscription_controller.dart';
import 'widgets/add_photo_box.dart';
import 'widgets/custom_questions_section.dart';
import 'widgets/place_form.dart';
import 'widgets/guid_lines_box.dart';
import '../../../../common/widgets/animations/fade_in_slide.dart';

class AddNewPlaceScreen extends StatelessWidget {
  const AddNewPlaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PlaceController.instance;
    final subscriptionController = SubscriptionController.instance;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          controller.resetForm();
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          appBar: CustomAppBar(
            leadingIcon: Icons.clear,
            leadingOnPressed: () {
              controller.resetForm();
              Get.back();
            },
            // actions: [
            //   Obx(
            //     () => subscriptionController.hasActiveSubscription.value
            //         ? _buildPremiumBadge()
            //         : const SizedBox(),
            //   ),
            //   IconButton(
            //     icon: Icon(
            //       Icons.help_outline_rounded,
            //       color: AppColors.darkGrey,
            //     ),
            //     onPressed: () {},
            //   ),
            // ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ),
              child: Form(
                key: controller.placeFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    FadeInSlide(
                      duration: const Duration(milliseconds: 600),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppLocalizations.of(context).createNewPlace,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSizes.xs),
                          Text(
                            AppLocalizations.of(context).shareFavoriteSpot,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Theme.of(context).hintColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    FadeInSlide(
                      delay: const Duration(milliseconds: 200),
                      child: const AddPhotoBox(),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    FadeInSlide(
                      delay: const Duration(milliseconds: 300),
                      child: const PlaceForm(),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    FadeInSlide(
                      delay: const Duration(milliseconds: 400),
                      child: const CustomQuestionsSection(),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    FadeInSlide(
                      delay: const Duration(milliseconds: 500),
                      child: const CommunityGuidelinesBox(),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),

                    FadeInSlide(
                      delay: const Duration(milliseconds: 600),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => controller.createPlace(),
                          child: Text(
                            AppLocalizations.of(context).createNewPlace,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwSections),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumBadge() {
    return Container(
      margin: const EdgeInsets.only(right: AppSizes.sm),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.sm,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        border: Border.all(color: AppColors.primaryColor),
      ),
      child: Row(
        children: [
          Icon(Icons.star_rounded, size: 14, color: AppColors.primaryColor),
          const SizedBox(width: 4),
          Text(
            // 'PREMIUM',
            AppLocalizations.of(Get.context!).premiumFeature,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaTips(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.sm),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.borderRadiusMd),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: AppColors.primaryColor),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Text(
              '📸 Tap to select photos • 🎥 Videos optional (max 1 min)',
              style: TextStyle(fontSize: 12, color: AppColors.dark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateButton(
    PlaceController controller,
    SubscriptionController subscriptionController,
  ) {
    return SizedBox(
      width: double.infinity,
      child: Obx(() {
        if (subscriptionController.hasActiveSubscription.value) {
          // User has subscription - show normal create button
          return ElevatedButton(
            onPressed: () => controller.createPlace(),
            // child: const Text('Create Place'),
            child: Text(AppLocalizations.of(Get.context!).createNewPlace),
          );
        } else {
          // User doesn't have subscription - show upgrade button
          return ElevatedButton(
            onPressed: () {
              subscriptionController.showSubscriptionRequired(
                Get.context!,
                // message: 'Create unlimited places with Premium subscription',
                message: AppLocalizations.of(Get.context!).getUnlimitedAccess,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: AppColors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star_rounded, size: 20),
                SizedBox(width: AppSizes.sm),
                // Text('Upgrade to Create Place'),
                Text(AppLocalizations.of(Get.context!).upgradeToCreate),
              ],
            ),
          );
        }
      }),
    );
  }
}
