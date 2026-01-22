// following_followers_stats.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import '../../../../../localization/app_localizations.dart';
import '../../../controllers/creators_controller.dart';

class FollowingFollowersStats extends StatelessWidget {
  const FollowingFollowersStats({
    super.key,
    required this.creatorId,
    this.showFollowingButton = false,
  });

  final String creatorId;
  final bool showFollowingButton;

  @override
  Widget build(BuildContext context) {
    final creatorsController = CreatorsController.instance;
    final currentUserId = UserController.instance.user.value.id;
    final isCurrentUser = currentUserId == creatorId;

    return Obx(() {
      final followingCount = creatorsController.followerCounts[creatorId] ?? 0;
      final stats = creatorsController.getCreatorStats(creatorId);
      final placesCount = stats.places;

      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Places Count
          _buildStatItem(
            context,
            count: placesCount,
            // label: placesCount == 1 ? 'Place' : 'Places',
            label: placesCount == 1 ? txt.places : txt.places,
            onTap: () {
              // Show creator places
              creatorsController.setViewingCreator(
                creatorsController.allCreators.firstWhere(
                  (c) => c.id == creatorId,
                ),
              );
              final creator = creatorsController.allCreators.firstWhere(
                (c) => c.id == creatorId,
              );
              // Get.toNamed('/creator-places/$creatorId');
              Get.to(() => CreatorDetailsScreen(creator: creator));
            },
          ),

          // Followers
          _buildStatItem(
            context,
            count: followingCount,
            label: followingCount == 1 ? txt.followers : txt.followers,
            onTap: () {
              creatorsController.showFollowersPopup(creatorId, context);
            },
          ),

          // Following (only for current user)
          if (isCurrentUser)
            StreamBuilder<int>(
              stream: creatorsController.userRepository.getFollowingCountStream(
                currentUserId!,
              ),
              builder: (context, snapshot) {
                final followingCount = snapshot.data ?? 0;
                return _buildStatItem(
                  context,
                  count: followingCount,
                  label: txt.following,
                  onTap: () {
                    creatorsController.showFollowingPopup(
                      currentUserId,
                      context,
                    );
                  },
                );
              },
            )
          else if (showFollowingButton)
            // Follow Button for other users
            _buildFollowButton(creatorsController, creatorId),
        ],
      );
    });
  }

  Widget _buildStatItem(
    BuildContext context, {
    required int count,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primaryColor,
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildFollowButton(CreatorsController controller, String creatorId) {
    return Column(
      children: [
        Obx(() {
          final isFollowing = controller.isFollowing(creatorId);
          return ElevatedButton(
            onPressed: () => controller.toggleFollow(creatorId),
            style: ElevatedButton.styleFrom(
              backgroundColor: isFollowing
                  ? Colors.grey.shade100
                  : AppColors.primaryColor,
              foregroundColor: isFollowing
                  ? Colors.grey.shade800
                  : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            ),
            child: Text(
              // isFollowing ? 'Following' : 'Follow',
              isFollowing ? txt.following : txt.follow,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          );
        }),
        const SizedBox(height: AppSizes.xs),
        Text(
          // 'Follow',
          txt.follow,
          style: TextStyle(fontSize: 12, color: Colors.transparent),
        ),
      ],
    );
  }
}
