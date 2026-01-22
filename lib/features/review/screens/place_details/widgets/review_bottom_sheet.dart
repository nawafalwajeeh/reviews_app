import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:reviews_app/common/widgets/place/rating/rating_indicator.dart';
import 'package:reviews_app/features/review/screens/place_reviews/widgets/user_review_card.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../../models/place_model.dart';
import '../../../controllers/review_controller.dart';
import '../../place_reviews/widgets/rating_progress_indicator.dart';

class ReviewBottomSheet extends StatelessWidget {
  final PlaceModel place;
  final String? highlightId;

  const ReviewBottomSheet({super.key, required this.place, this.highlightId});

  static void show(
    BuildContext context,
    PlaceModel place, {
    String? highlightId,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          ReviewBottomSheet(place: place, highlightId: highlightId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      ReviewController(placeId: place.id),
      tag: place.id,
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              // Drag Handle
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.defaultSpace,
                  vertical: AppSizes.sm,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Obx(() {
                      final count =
                          controller.currentPlaceReviewsCount.value > 0
                          ? controller.currentPlaceReviewsCount.value
                          : place.reviewsCount;
                      return Text(
                        '${AppLocalizations.of(context).reviews} ($count)',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      );
                    }),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey.withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                ),
              ),

              const Divider(height: 1),

              // Content
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (scrollInfo) {
                    if (!controller.isLoadingMoreReviews.value &&
                        controller.hasMoreReviews.value &&
                        scrollInfo.metrics.pixels >=
                            scrollInfo.metrics.maxScrollExtent - 200) {
                      controller.loadMorePlaceReviews();
                    }
                    return false;
                  },
                  child: RefreshIndicator(
                    onRefresh: () async => await controller.fetchPlaceReviews(),
                    child: ListView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(AppSizes.defaultSpace),
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        // Rating Summary
                        GetBuilder<ReviewController>(
                          tag: place.id,
                          builder: (controller) {
                            final currentRating =
                                controller.currentPlaceRating.value > 0
                                ? controller.currentPlaceRating.value
                                : place.averageRating;

                            final currentRatingDistribution =
                                controller
                                    .currentPlaceRatingDistribution
                                    .isNotEmpty
                                ? controller.currentPlaceRatingDistribution
                                : place.ratingDistribution;

                            final currentReviewsCount =
                                controller.currentPlaceReviewsCount.value > 0
                                ? controller.currentPlaceReviewsCount.value
                                : place.reviewsCount;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(context).ratingsVerified,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSizes.spaceBtwItems),
                                OverallPlaceRating(
                                  rating: currentRating.toStringAsFixed(1),
                                  totalReviews: currentReviewsCount,
                                  ratingDistribution: currentRatingDistribution,
                                ),
                                const SizedBox(height: AppSizes.spaceBtwItems),
                                AppRatingBarIndicator(rating: currentRating),
                                const SizedBox(height: AppSizes.xs),
                                Text(
                                  '$currentReviewsCount ${AppLocalizations.of(context).reviews}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: AppSizes.spaceBtwSections),

                        // Reviews List
                        Obx(() {
                          if (controller.isFetchingReviews.value &&
                              controller.placeReviews.isEmpty) {
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(AppSizes.defaultSpace),
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            );
                          }

                          if (controller.placeReviews.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  AppSizes.defaultSpace * 2,
                                ),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.rate_review_outlined,
                                      size: 64,
                                      color: Colors.grey[400],
                                    ),
                                    const SizedBox(height: AppSizes.md),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      ).noReviewsFound,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(color: Colors.grey[600]),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          // Just the list items now
                          return AnimationLimiter(
                            child: ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount:
                                  controller.placeReviews.length +
                                  1, // +1 for loader
                              separatorBuilder: (_, __) => const SizedBox(
                                height: AppSizes.spaceBtwItems,
                              ),
                              itemBuilder: (context, index) {
                                if (index == controller.placeReviews.length) {
                                  // Loader
                                  return Obx(() {
                                    return controller.isLoadingMoreReviews.value
                                        ? const Center(
                                            child: Padding(
                                              padding: EdgeInsets.all(16.0),
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          )
                                        : const SizedBox.shrink();
                                  });
                                }
                                return AnimationConfiguration.staggeredList(
                                  position: index,
                                  duration: const Duration(milliseconds: 375),
                                  child: SlideAnimation(
                                    verticalOffset: 50.0,
                                    child: FadeInAnimation(
                                      child: UserReviewCard(
                                        review: controller.placeReviews[index],
                                        highlightReviewId: highlightId,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
