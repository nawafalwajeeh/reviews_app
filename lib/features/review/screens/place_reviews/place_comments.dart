// screens/place_comments_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/place/rating/rating_indicator.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import '../../controllers/comment_controller.dart';
import '../../models/place_model.dart';
import '../place_reviews/widgets/comment_input_field.dart';
import 'widgets/comment_card.dart';

import 'widgets/rating_progress_indicator.dart'; // Add this import

class PlaceCommentsScreen extends StatelessWidget {
  final PlaceModel place;
  final bool isBottomSheet;
  final String? highlightId;

  const PlaceCommentsScreen({
    super.key,
    required this.place,
    this.isBottomSheet = false,
    this.highlightId,
  });

  @override
  Widget build(BuildContext context) {
    final CommentController commentController = Get.put(CommentController());
    final double keyboardOffset = MediaQuery.of(context).viewInsets.bottom;
    final txt = AppLocalizations.of(context);

    // Initialize comments when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      commentController.initializeComments(place);
    });

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: isBottomSheet
          ? null
          : CustomAppBar(
              showBackArrow: true,
              title: Text(txt.comments),
            ),
      body: Column(
        children: [
          if (isBottomSheet)
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(2),
              ),
            ),

          /// -- Scrollable Content
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (scrollInfo) {
                // Pagination Trigger
                if (!commentController.isLoadingMoreComments.value &&
                    commentController.hasMoreComments.value &&
                    scrollInfo.metrics.pixels >=
                        scrollInfo.metrics.maxScrollExtent - 200) {
                  commentController.loadMoreComments();
                }
                return false;
              },
              child: RefreshIndicator(
                onRefresh: () async => await commentController.fetchComments(),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.defaultSpace),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(txt.ratingsVerified),
                            const SizedBox(height: AppSizes.spaceBtwItems),

                            Obx(() {
                              final currentPlace =
                                  commentController.place.value ?? place;
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  OverallPlaceRating(
                                    rating: currentPlace.averageRating
                                        .toStringAsFixed(1),
                                    totalReviews: currentPlace.reviewsCount,
                                    ratingDistribution:
                                        currentPlace.ratingDistribution,
                                  ),

                                  /// Rating Bar Indicator
                                  AppRatingBarIndicator(
                                    rating: currentPlace.averageRating,
                                  ),
                                  Text(
                                    '${currentPlace.reviewsCount} ${txt.reviews}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall,
                                  ),
                                ],
                              );
                            }),
                            const SizedBox(height: AppSizes.spaceBtwSections),

                            // Header for Comments Section
                            Obx(
                              () => Text(
                                '${txt.comments} (${commentController.comments.length})',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceBtwItems),
                          ],
                        ),
                      ),
                    ),

                    // Comments List
                    Obx(() {
                      if (commentController.isFetchingComments.value) {
                        return const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(AppSizes.defaultSpace),
                              child: CircularProgressIndicator(),
                            ),
                          ),
                        );
                      }

                      if (commentController.comments.isEmpty) {
                        return SliverToBoxAdapter(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.comment,
                                  size: 64,
                                  color: Colors.grey,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  txt.noCommentsYet,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  txt.beFirstToComment,
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return AnimationLimiter(
                        child: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            if (index == commentController.comments.length) {
                              // Loader at the bottom
                              return Obx(() {
                                return commentController
                                        .isLoadingMoreComments
                                        .value
                                    ? const Center(
                                        child: Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: CircularProgressIndicator(),
                                        ),
                                      )
                                    : const SizedBox.shrink();
                              });
                            }
                            final comment = commentController.comments[index];
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: const Duration(milliseconds: 375),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: CommentCard(
                                    comment: comment,
                                    highlightCommentId: highlightId,
                                  ),
                                ),
                              ),
                            );
                          }, childCount: commentController.comments.length + 1),
                        ),
                      );
                    }),

                    // Bottom Padding
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSizes.defaultSpace),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// -- Comment Input Field
          const BottomCommentInputField(),

          if (keyboardOffset == 0)
            SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
