import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/place/rating/rating_indicator.dart';
import 'package:reviews_app/features/review/screens/place_reviews/widgets/user_review_card.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import '../../../../localization/app_localizations.dart';
import '../../models/place_model.dart';
import '../../controllers/review_controller.dart'; // Import the controller
import 'widgets/rating_progress_indicator.dart';

class PlaceReviewsScreen extends StatelessWidget {
  final PlaceModel place;

  const PlaceReviewsScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    // 1. Initialize the controller (GetX handles lifecycle and instance).
    // Assuming place.id is available and correct.
    final controller = Get.put(ReviewController(placeId: place.id));

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        showBackArrow: true,
        // title: Text('Rating & Reviews'),
        // title: Text(AppLocalizations.of(context).ratingReviews),
        title: Text(
          '${AppLocalizations.of(context).ratingReviews} & ${AppLocalizations.of(context).reviews}',
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (!controller.isLoadingMoreReviews.value &&
                    controller.hasMoreReviews.value &&
                    scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent * 0.9) {
                  controller.loadMorePlaceReviews();
                }
                return false;
              },
              child: RefreshIndicator(
                onRefresh: () async => await controller.fetchPlaceReviews(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(AppSizes.defaultSpace),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Title
                      Text(AppLocalizations.of(context).ratingsVerified),
                      const SizedBox(height: AppSizes.spaceBtwItems),

                      /// Overall Rating Indicator - Use GetBuilder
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
                              OverallPlaceRating(
                                rating: currentRating.toStringAsFixed(1),
                                totalReviews: currentReviewsCount,
                                ratingDistribution: currentRatingDistribution,
                              ),

                              /// Rating Bar Indicator
                              AppRatingBarIndicator(rating: currentRating),
                              Text(
                                '$currentReviewsCount ${AppLocalizations.of(context).reviews}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: AppSizes.spaceBtwSections),

                      /// User Reviews List - Using Obx and Paginated List
                      Obx(() {
                        if (controller.isFetchingReviews.value &&
                            controller.placeReviews.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (controller.placeReviews.isEmpty) {
                          return Center(
                            child: Text(
                              AppLocalizations.of(context).noReviewsFound,
                            ),
                          );
                        }

                        return ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: controller.placeReviews.length,
                          separatorBuilder: (_, index) =>
                              const SizedBox(height: AppSizes.spaceBtwSections),
                          itemBuilder: (_, index) {
                            final review = controller.placeReviews[index];
                            return UserReviewCard(review: review);
                          },
                        );
                      }),

                      // Bottom Loader for Pagination
                      Obx(() {
                        return controller.isLoadingMoreReviews.value
                            ? const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16.0),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              )
                            : const SizedBox.shrink();
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
