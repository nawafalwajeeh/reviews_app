import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../../../common/widgets/appbar/appbar.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';
import '../../controllers/post_controller.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../common/widgets/animations/fade_in_slide.dart';
import 'widgets/post_media_box.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final PostController _controller = PostController.instance;

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final appLocalizations = AppLocalizations.of(context);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          _controller.resetForm();
        }
      },
      child: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Scaffold(
          backgroundColor: dark ? AppColors.dark : Colors.white,
          appBar: CustomAppBar(
            title: Text(
              appLocalizations.writeReview,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            leadingIcon: Icons.clear,
            leadingOnPressed: () {
              _controller.resetForm();
              Get.back();
            },
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  // Header
                  FadeInSlide(
                    duration: const Duration(milliseconds: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appLocalizations.writeReview,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSizes.xs),
                        Text(
                          appLocalizations.shareExperienceWorld,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Theme.of(context).hintColor),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Content Section
                  FadeInSlide(
                    delay: const Duration(milliseconds: 200),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title Input
                        _buildSectionTitle(appLocalizations.postTitle),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        TextField(
                          controller: _controller.titleController,
                          maxLines: 1,
                          maxLength: 100,
                          decoration: InputDecoration(
                            hintText: appLocalizations.postTitleHint,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            filled: true,
                            fillColor: dark
                                ? AppColors.darkerGrey
                                : Colors.grey.shade50,
                          ),
                        ),
                        const SizedBox(height: AppSizes.spaceBtwSections),

                        // Location Selection (Optional)
                        _buildSectionTitle(
                          appLocalizations.mentionPlaceOptional,
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        GestureDetector(
                          onTap: _controller.selectPlace,
                          child: Obx(
                            () => Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: dark
                                    ? AppColors.darkerGrey
                                    : Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color:
                                      _controller.selectedPlaceId.value.isEmpty
                                      ? (dark
                                            ? Colors.grey.shade800
                                            : Colors.grey.shade300)
                                      : AppColors.primaryColor,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Iconsax.location5,
                                    color:
                                        _controller
                                            .selectedPlaceId
                                            .value
                                            .isEmpty
                                        ? Colors.grey
                                        : AppColors.primaryColor,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Text(
                                      _controller
                                              .selectedPlaceName
                                              .value
                                              .isEmpty
                                          ? appLocalizations.selectAPlace
                                          : _controller.selectedPlaceName.value,
                                      style: TextStyle(
                                        color:
                                            _controller
                                                .selectedPlaceId
                                                .value
                                                .isEmpty
                                            ? Colors.grey
                                            : (dark
                                                  ? Colors.white
                                                  : Colors.black),
                                        fontWeight:
                                            _controller
                                                .selectedPlaceId
                                                .value
                                                .isEmpty
                                            ? FontWeight.normal
                                            : FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey.shade400,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Media Section
                  FadeInSlide(
                    delay: const Duration(milliseconds: 300),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(
                          appLocalizations.photos.capitalizeFirst ??
                              appLocalizations.photos,
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        const PostMediaBox(),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Rating Section
                  FadeInSlide(
                    delay: const Duration(milliseconds: 400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(appLocalizations.starRating),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        Center(
                          child: Obx(
                            () => RatingBar.builder(
                              initialRating: _controller.rating.value,
                              minRating: 0,
                              direction: Axis.horizontal,
                              allowHalfRating: true,
                              itemCount: 5,
                              itemSize: 40,
                              itemPadding: const EdgeInsets.symmetric(
                                horizontal: 4.0,
                              ),
                              itemBuilder: (context, _) => const Icon(
                                Icons.star_rounded,
                                color: Colors.orange,
                              ),
                              onRatingUpdate: (rating) =>
                                  _controller.rating.value = rating,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Content Section
                  FadeInSlide(
                    delay: const Duration(milliseconds: 500),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(appLocalizations.yourExperience),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        TextField(
                          controller: _controller.contentController,
                          maxLines: 5,
                          decoration: InputDecoration(
                            hintText: appLocalizations.experienceHint,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Categories Section & Options
                  FadeInSlide(
                    delay: const Duration(milliseconds: 600),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionTitle(appLocalizations.categories),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _controller.availableCategories.map((cat) {
                            return Obx(() {
                              final isSelected = _controller.selectedCategories
                                  .contains(cat);
                              return FilterChip(
                                label: Text(
                                  _controller.getLocalizedCategory(cat),
                                ),
                                selected: isSelected,
                                onSelected: (_) =>
                                    _controller.toggleCategory(cat),
                                selectedColor: AppColors.primaryColor
                                    .withValues(alpha: 0.1),
                                checkmarkColor: AppColors.primaryColor,
                                labelStyle: TextStyle(
                                  color: isSelected
                                      ? AppColors.primaryColor
                                      : (dark ? Colors.white : Colors.black),
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              );
                            });
                          }).toList(),
                        ),
                        const SizedBox(height: AppSizes.spaceBtwSections),

                        // Options Section
                        _buildSectionTitle(appLocalizations.reviewOptions),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        Obx(
                          () => SwitchListTile(
                            title: Text(appLocalizations.postAnonymously),
                            subtitle: Text(
                              appLocalizations.postAnonymouslyDesc,
                            ),
                            value: _controller.anonymous.value,
                            onChanged: (val) =>
                                _controller.anonymous.value = val,
                            activeThumbColor: AppColors.primaryColor,
                          ),
                        ),
                        Obx(
                          () => SwitchListTile(
                            title: Text(appLocalizations.recommendToFriends),
                            subtitle: Text(
                              appLocalizations.recommendToFriendsDesc,
                            ),
                            value: _controller.recommendToFriends.value,
                            onChanged: (val) =>
                                _controller.recommendToFriends.value = val,
                            activeThumbColor: AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),

                  // Submit Button
                  FadeInSlide(
                    delay: const Duration(milliseconds: 700),
                    child: SizedBox(
                      width: double.infinity,
                      child: Obx(
                        () => ElevatedButton(
                          onPressed: _controller.isLoading.value
                              ? null
                              : _controller.createPost,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _controller.isLoading.value
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(appLocalizations.publishPost),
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
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    );
  }
}
