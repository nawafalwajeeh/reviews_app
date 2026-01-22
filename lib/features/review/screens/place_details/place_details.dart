import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:readmore/readmore.dart';
import 'package:reviews_app/features/review/controllers/comment_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../../../common/widgets/texts/section_heading.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../data/repositories/place/place_repository.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../controllers/place_controller.dart';
import '../../controllers/review_controller.dart';
import '../../../../features/chat/controllers/chat_controller.dart';
import '../../models/place_model.dart';
import 'widgets/barcode_section.dart';
import 'widgets/details_image_slider.dart';
import 'widgets/place_aminities.dart';
import 'widgets/place_map_section.dart';
import 'widgets/place_meta_data.dart';
import 'widgets/rating_share.dart';
import 'widgets/write_review.dart';
import 'widgets/review_bottom_sheet.dart';
import 'widgets/comment_bottom_sheet.dart';

class PlaceDetailsScreen extends StatefulWidget {
  final PlaceModel place;
  final String? initialBottomSheet; // 'review' or 'comment'
  final String? highlightId;
  final String? heroTag;

  const PlaceDetailsScreen({
    super.key,
    required this.place,
    this.initialBottomSheet,
    this.highlightId,
    this.heroTag,
  });

  @override
  State<PlaceDetailsScreen> createState() => _PlaceDetailsScreenState();
}

class _PlaceDetailsScreenState extends State<PlaceDetailsScreen> {
  late Stream<PlaceModel> _placeStream;

  @override
  void initState() {
    super.initState();
    _placeStream = PlaceRepository.instance.streamSinglePlace(widget.place.id);
    // Record view when place details are opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      PlaceController.instance.recordPlaceView(widget.place.id);

      // Open initial bottom sheet if specified
      if (widget.initialBottomSheet == 'review') {
        ReviewBottomSheet.show(
          context,
          widget.place,
          highlightId: widget.highlightId,
        );
      } else if (widget.initialBottomSheet == 'comment') {
        CommentBottomSheet.show(
          context,
          widget.place,
          highlightId: widget.highlightId,
        );
      }
    });
  }

  Future<void> _refreshPlace() async {
    setState(() {
      _placeStream = PlaceRepository.instance.streamSinglePlace(
        widget.place.id,
      );
    });
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final userId = AuthenticationRepository.instance.getUserID;
    final creatorId = widget.place.userId;
    final commentController = Get.put(CommentController());

    // Ensure controller is initialized for THIS place (fixing singleton issue on navigation)
    if (commentController.currentPlaceId != widget.place.id) {
      commentController.initializeComments(widget.place);
    }

    Get.put(
      ReviewController(
        placeId: widget.place.id,
        placeOwnerId: widget.place.userId,
        placeName: widget.place.title,
      ),
      tag: widget.place.id,
    );

    debugPrint('UserId: $userId, creatorId: $creatorId');

    return Scaffold(
      extendBodyBehindAppBar: true,
      // floatingActionButton:
      floatingActionButton: userId != creatorId
          ? FloatingActionButton.extended(
              onPressed: () {
                final chatController = Get.put(ChatController());

                chatController.startChatWithPlaceCreator(widget.place);
              },
              //  label: Text(AppLocalizations.of(context).chat),
              // label: Text('Chat'),
              // label: Text(txt.chat),
              label: const Text(''),
              icon: const Icon(Icons.chat),
              backgroundColor: AppColors.primaryColor,
            )
          : null,
      // floatingActionButtonLocation: FloatingActionButtonLocation.miniEndDocked,
      body: StreamBuilder<PlaceModel>(
        key: ValueKey(_placeStream),
        stream: _placeStream,
        initialData: widget.place,
        builder: (context, snapshot) {
          final currentPlace = snapshot.data ?? widget.place;

          return RefreshIndicator(
            onRefresh: _refreshPlace,
            child: Stack(
              children: [
                SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// -- Place Image Slider & Custom AppBar
                      PlaceImageSlider(
                        place: currentPlace,
                        heroTag: widget.heroTag,
                      ),

                      /// -- Details Content Section
                      Padding(
                        padding: const EdgeInsets.all(AppSizes.defaultSpace),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// -- Place Metadata (Title, Location, Category)
                            PlaceMetadata(place: currentPlace),
                            const SizedBox(height: AppSizes.spaceBtwItems),

                            /// -- Rating, Share, and **Like Widget**
                            _buildRatingSectionWithGetBuilder(currentPlace),
                            const SizedBox(height: AppSizes.spaceBtwItems),

                            // Align(
                            //   alignment: Alignment.center,
                            //   child: PlaceLikeButton(placeId: currentPlace.id),
                            // ),
                            const SizedBox(height: AppSizes.spaceBtwSections),

                            /// -- Overview & Description
                            AppSectionHeading(
                              title: AppLocalizations.of(
                                context,
                              ).placeDescription,
                              showActionButton: false,
                            ),

                            const SizedBox(height: AppSizes.spaceBtwItems),

                            ReadMoreText(
                              currentPlace.description,
                              trimLines: 2,
                              trimMode: TrimMode.Line,
                              trimCollapsedText: AppLocalizations.of(
                                context,
                              ).showMore,
                              trimExpandedText: AppLocalizations.of(
                                context,
                              ).showLess,
                              moreStyle: TextStyle(
                                color: AppColors.primaryColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                              lessStyle: TextStyle(
                                color: AppColors.primaryColor,
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),

                            const SizedBox(height: AppSizes.spaceBtwSections),

                            /// -- Map Section
                            if (currentPlace.latitude != 0.0 &&
                                currentPlace.longitude != 0.0)
                              Column(
                                children: [
                                  PlaceMapSection(
                                    latitude: currentPlace.latitude,
                                    longitude: currentPlace.longitude,
                                    placeName: currentPlace.title,
                                    rating: currentPlace.averageRating,
                                    categoryId: currentPlace.categoryId,
                                  ),
                                  const SizedBox(
                                    height: AppSizes.spaceBtwSections,
                                  ),
                                ],
                              ),

                            /// -- Tags Section
                            AppSectionHeading(
                              title: AppLocalizations.of(context).tags,
                              showActionButton: false,
                            ),

                            AmenitiesSection(tags: currentPlace.tags ?? []),
                            const SizedBox(height: AppSizes.spaceBtwSections),

                            /// -- Review Section
                            WriteReviewWithQuestionsSection(
                              placeId: currentPlace.id,
                              place: currentPlace,
                            ),

                            const SizedBox(height: AppSizes.spaceBtwItems),

                            /// -- Barcode Section
                            if (currentPlace.barcodeData.isNotEmpty)
                              Column(
                                children: [
                                  BarcodeSection(place: currentPlace),
                                  const SizedBox(
                                    height: AppSizes.spaceBtwItems,
                                  ),
                                ],
                              ),

                            const Divider(),

                            /// -- Interactive Preview Section (Antigravity Style)
                            AnimationConfiguration.staggeredList(
                              position: 6,
                              duration: const Duration(milliseconds: 800),
                              child: SlideAnimation(
                                verticalOffset: 50.0,
                                curve: Curves.elasticOut, // Spring Physics
                                child: FadeInAnimation(
                                  child: _buildInteractivePreviewSection(
                                    context,
                                    currentPlace,
                                    commentController,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// GetBuilder for only rating-related data
  Widget _buildRatingSectionWithGetBuilder(PlaceModel currentPlace) {
    return GetBuilder<ReviewController>(
      tag: currentPlace.id,
      builder: (controller) {
        // Use controller data if available, otherwise use initial place data
        final currentRating = controller.currentPlaceRating.value > 0
            ? controller.currentPlaceRating.value
            : currentPlace.averageRating;

        final currentRatingDistribution =
            controller.currentPlaceRatingDistribution.isNotEmpty
            ? controller.currentPlaceRatingDistribution
            : currentPlace.ratingDistribution;

        final currentReviewsCount =
            controller.currentPlaceReviewsCount.value > 0
            ? controller.currentPlaceReviewsCount.value
            : currentPlace.reviewsCount;

        // Create a temporary place with updated rating data
        final updatedPlace = currentPlace.copyWith(
          averageRating: currentRating,
          ratingDistribution: currentRatingDistribution,
          reviewsCount: currentReviewsCount,
        );

        return RatingAndShareWidget(place: updatedPlace);
      },
    );
  }

  /// -- Interactive Preview Section (Antigravity Style)
  Widget _buildInteractivePreviewSection(
    BuildContext context,
    PlaceModel place,
    CommentController commentController,
  ) {
    // Ensuring the controller is available
    final selectedTab = 0.obs; // 0 for Reviews, 1 for Comments

    return Column(
      children: [
        // Horizontal Chips for Switching
        Obx(
          () => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildTabChip(
                  context: context,
                  label:
                      '${AppLocalizations.of(context).reviews} (${place.reviewsCount})',
                  isSelected: selectedTab.value == 0,
                  onTap: () => selectedTab.value = 0,
                  icon: Icons.rate_review_outlined,
                ),
                const SizedBox(width: AppSizes.md),
                _buildTabChip(
                  context: context,
                  // label:'${AppLocalizations.of(context).comments} (${place.commentCount})',
                  label:
                      '${AppLocalizations.of(context).comments} (${commentController.comments.length})',
                  isSelected: selectedTab.value == 1,
                  onTap: () => selectedTab.value = 1,
                  icon: Icons.comment_outlined,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSizes.spaceBtwItems),

        // Glassmorphism Card for Latest Preview
        Obx(() {
          final isReviews = selectedTab.value == 0;
          return GestureDetector(
            onTap: () {
              if (isReviews) {
                ReviewBottomSheet.show(context, place);
              } else {
                CommentBottomSheet.show(context, place);
              }
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.1),
                    Colors.white.withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isReviews
                              ? AppLocalizations.of(context).reviews
                              : AppLocalizations.of(context).comments,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: AppColors.primaryColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      // isReviews
                      //     ? "Tap to see what people are saying about this place..."
                      //     : "Explore the latest discussions and insights...",
                      isReviews
                          ? AppLocalizations.of(context).reviewsExploreHint
                          : AppLocalizations.of(context).discussionsExploreHint,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[400],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTabChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: AppSizes.sm,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected
                ? AppColors.primaryColor
                : Colors.grey.withValues(alpha: 0.3),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Colors.grey,
            ),
            const SizedBox(width: AppSizes.xs),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
