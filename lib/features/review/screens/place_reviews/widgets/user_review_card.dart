import 'package:flutter/material.dart';
import 'package:readmore/readmore.dart';
import 'package:reviews_app/common/widgets/place/rating/rating_indicator.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/features/review/models/question_answer_model.dart';
import 'package:reviews_app/features/review/models/review_model.dart';
import 'package:reviews_app/features/review/models/reply_model.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/effects/glowing_wrapper.dart';
import 'package:reviews_app/common/widgets/dialogs/report_content_dialog.dart';

import '../../../controllers/review_controller.dart';

class UserReviewCard extends StatelessWidget {
  /// We now require a ReviewModel to display actual data
  final ReviewModel review;
  final String? highlightReviewId;

  const UserReviewCard({
    super.key,
    required this.review,
    this.highlightReviewId,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final txt = AppLocalizations.of(context);
    final reviewController = Get.find<ReviewController>(tag: review.placeId);

    // Assuming AppHelperFunctions has a method to format DateTime
    final formattedDate = AppHelperFunctions.getFormattedDate(review.timestamp);

    // final formattedDate = AppHelperFunctions.getFormattedDate(review.timestamp);

    return GlowingWrapper(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // Display user avatar
                  CircleAvatar(
                    backgroundImage: NetworkImage(review.userAvatar),
                    onBackgroundImageError: (exception, stackTrace) =>
                        const Icon(Icons.person),
                  ),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Display user name
                      Text(
                        review.userName,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      // Creator badge if the AUTHOR is the place owner
                      if (review.userId == review.placeOwnerId)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: AppColors.primaryColor,
                              width: 1,
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context).creator,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              _buildOptionsMenu(context, reviewController, txt),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          /// Review Details
          Row(
            children: [
              // Display rating
              AppRatingBarIndicator(rating: review.rating),
              const SizedBox(width: AppSizes.spaceBtwItems),
              // Display date
              Text(
                formattedDate,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          // Display review text
          ReadMoreText(
            review.reviewText,
            trimLines: 2,
            // trimExpandedText: ' show less',
            // trimCollapsedText: ' show more',
            trimExpandedText: txt.showLess,
            trimCollapsedText: txt.showMore,
            trimMode: TrimMode.Line,
            moreStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
            lessStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          /// Action Buttons (Like & Reply) - Only for Place Creators
          if (_isPlaceOwner())
            Row(
              children: [
                // Like Button
                Obx(() {
                  final isLiked = review.likes.contains(
                    AuthenticationRepository.instance.getUserID,
                  );
                  final likeCount = review.likes.length;

                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => reviewController.toggleReviewLike(review),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isLiked
                                ? AppColors.primaryColor
                                : Colors.grey.withValues(alpha: 0.3),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isLiked
                                  ? Icons.thumb_up
                                  : Icons.thumb_up_outlined,
                              size: 16,
                              color: isLiked
                                  ? AppColors.primaryColor
                                  : Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              likeCount.toString(),
                              style: TextStyle(
                                fontSize: 12,
                                color: isLiked
                                    ? AppColors.primaryColor
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(width: AppSizes.sm),
                // Reply Button
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => _handleReply(context),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.grey.withValues(alpha: 0.3),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.reply_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            review.repliesCount.toString(),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          /// Custom Question Answers Section (NEW)
          if (review.questionAnswers.isNotEmpty)
            _buildQuestionAnswersSection(context, dark),

          /// -- Replies Section
          _buildRepliesSection(reviewController),
        ],
      ),
    );
  }

  bool _isPlaceOwner() {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    return currentUserId == review.placeOwnerId;
  }

  void _handleReply(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final replyController = TextEditingController();

    // Show reply input dialog
    Get.defaultDialog(
      title: locale.replyToReview,
      content: TextField(
        controller: replyController,
        decoration: InputDecoration(
          hintText: locale.writeYourReply,
          border: const OutlineInputBorder(),
        ),
        maxLines: 3,
      ),
      textConfirm: locale.send,
      textCancel: locale.cancel,
      onConfirm: () async {
        final text = replyController.text.trim();
        if (text.isNotEmpty) {
          try {
            final reviewController = Get.find<ReviewController>(
              tag: review.placeId,
            );
            await reviewController.addReplyToReview(review, text);

            Get.back(); // Close dialog
            AppLoaders.successSnackBar(
              title: locale.success,
              message: locale.replyAddedSuccess,
            );
          } catch (e) {
            debugPrint('Error adding reply: $e');
            AppLoaders.errorSnackBar(
              title: locale.error,
              message: locale.failedToAddReply,
            );
          }
        }
      },
      onCancel: () => replyController.dispose(),
    );
  }

  /// Build Question Answers Section
  Widget _buildQuestionAnswersSection(BuildContext context, bool dark) {
    final txt = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Section Title
        Text(
          // 'Additional Answers:',
          txt.additionalAnswers,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: dark ? AppColors.light : AppColors.darkGrey,
          ),
        ),
        const SizedBox(height: AppSizes.sm),

        /// Question Answers List
        ...review.questionAnswers.map(
          (qa) => Padding(
            padding: const EdgeInsets.only(bottom: AppSizes.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Question
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '• ',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        qa.question,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                /// Answer
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.md,
                    vertical: AppSizes.sm,
                  ),
                  decoration: BoxDecoration(
                    color: dark ? AppColors.darkerGrey : AppColors.grey,
                    borderRadius: BorderRadius.circular(AppSizes.sm),
                    border: Border.all(
                      color: dark ? AppColors.darkGrey : AppColors.lightGrey,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    _formatAnswer(qa),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: dark ? AppColors.light : AppColors.dark,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRepliesSection(ReviewController reviewController) {
    if (review.repliesCount == 0) return const SizedBox.shrink();
    final txt = AppLocalizations.of(
      Get.context!,
    ); // Use Get.context for locale in non-build method

    return StreamBuilder<List<ReplyModel>>(
      stream: reviewController.reviewRepo.streamRepliesForReview(review.id),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final replies = snapshot.data!;
        return Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.only(left: 12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: AppColors.primaryColor.withValues(alpha: 0.3),
                width: 2,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: replies.map((reply) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          reply.userName,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryColor,
                              ),
                        ),
                        if (reply.userId == review.placeOwnerId &&
                            review.placeOwnerId.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: AppColors.primaryColor.withValues(
                                  alpha: 0.2,
                                ),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              txt.creator,
                              style: const TextStyle(
                                fontSize: 8,
                                color: AppColors.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reply.replyText,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  /// Format Answer Based on Question Type
  String _formatAnswer(QuestionAnswer qa) {
    final txt = AppLocalizations.of(Get.context!);
    // if (qa.answer == null) return 'Not answered';
    if (qa.answer == null) return txt.notAnswered;

    switch (qa.type) {
      case QuestionType.rating:
        final rating = qa.answer is double ? qa.answer as double : 0.0;
        // return '${rating.toStringAsFixed(1)} ${rating == 1 ? 'star' : 'stars'}';
        return '${rating.toStringAsFixed(1)} ${rating == 1 ? txt.star : txt.stars}';
      case QuestionType.yesOrNo:
        final answer = qa.answer is bool ? qa.answer as bool : false;
        // return answer ? 'Yes' : 'No';
        return answer ? txt.yes : txt.no;
      case QuestionType.text:
        final textAnswer = qa.answer?.toString() ?? '';
        // return textAnswer.isEmpty ? 'Not answered' : textAnswer;
        return textAnswer.isEmpty ? txt.notAnswered : textAnswer;
    }
  }

  Widget _buildOptionsMenu(
    BuildContext context,
    ReviewController reviewController,
    AppLocalizations txt,
  ) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      onSelected: (value) async {
        switch (value) {
          case 'delete':
            // Shows its own confirmation dialog or loader usually,
            // but controller.deleteReview() shows loader directly.
            // Good to add confirmation dialog here?
            // The existing deleteReview uses FullScreenLoader but no confirmation dialog INSIDE it?
            // Let's check localization keys: deleteReviewConfirmation exists.

            Get.defaultDialog(
              title: txt.deleteReview,
              middleText: txt.deleteReviewConfirmation,
              textConfirm: txt.yes,
              textCancel: txt.no,
              confirmTextColor: Colors.white,
              onConfirm: () {
                Get.back(); // Close dialog
                reviewController.deleteReview();
              },
            );
            break;
          case 'report':
            await Get.bottomSheet(
              ReportContentDialog(contentId: review.id, contentType: 'review'),
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
            );
            break;
          case 'block':
            Get.snackbar(
              txt.blockUser,
              'Functionality coming soon',
              snackPosition: SnackPosition.BOTTOM,
            );
            break;
        }
      },
      itemBuilder: (BuildContext context) {
        final currentUserId = AuthenticationRepository.instance.getUserID;
        final isAuthor = currentUserId == review.userId;

        if (isAuthor) {
          return [
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    txt.deleteReview,
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
              ),
            ),
          ];
        } else {
          return [
            PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  const Icon(
                    Icons.flag_rounded,
                    color: Colors.orange,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    txt.reportIssues,
                  ), // Using reportIssues as generic report
                ],
              ),
            ),
            PopupMenuItem(
              value: 'block',
              child: Row(
                children: [
                  const Icon(Icons.block_rounded, color: Colors.red, size: 18),
                  const SizedBox(width: 8),
                  Text(txt.blockUser),
                ],
              ),
            ),
          ];
        }
      },
    );
  }
}
