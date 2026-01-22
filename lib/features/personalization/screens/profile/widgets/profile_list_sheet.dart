import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/loaders/animation_loader.dart';
import 'package:reviews_app/common/widgets/post/post_card.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/image_strings.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/cloud_helper_functions.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../../../common/widgets/images/circular_image.dart';
import 'package:reviews_app/data/repositories/post/post_repository.dart';
import 'package:reviews_app/common/widgets/place/place_card.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/features/review/screens/place/edit_place.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';

enum ProfileListType { followers, following, places, posts }

class ProfileListSheet extends StatelessWidget {
  final ProfileListType type;
  final String userId;
  final String title;

  const ProfileListSheet({
    super.key,
    required this.type,
    required this.userId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.dark : AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSizes.cardRadiusLg),
          topRight: Radius.circular(AppSizes.cardRadiusLg),
        ),
      ),
      child: Column(
        children: [
          // Handle Bar
          const SizedBox(height: AppSizes.sm),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.all(AppSizes.md),
            child: Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),

          const Divider(),

          // List Content
          Expanded(child: _buildListContent()),
        ],
      ),
    );
  }

  Widget _buildListContent() {
    switch (type) {
      case ProfileListType.followers:
        return _buildUserList(
          UserRepository.instance.getFollowersStream(userId),
        );
      case ProfileListType.following:
        return _buildUserList(
          UserRepository.instance.getFollowingStream(userId),
        );
      case ProfileListType.places:
        return _buildPlacesList();
      case ProfileListType.posts:
        return _buildPostsList();
    }
  }

  Widget _buildUserList(Stream<List<UserModel>> stream) {
    return StreamBuilder<List<UserModel>>(
      stream: stream,
      builder: (context, snapshot) {
        final widget = AppCloudHelperFunctions.checkMultiRecordState(
          snapshot: snapshot,
          loader: AppAnimationLoaderWidget(
            // text: 'Loading users...',
            text: txt.loading,
            animation: AppImages.docerAnimation,
          ),
        );
        if (widget != null) return widget;

        final users = snapshot.data!;

        return ListView.separated(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          itemCount: users.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppSizes.spaceBtwItems),
          itemBuilder: (_, index) {
            final user = users[index];
            return ListTile(
              leading: AppCircularImage(
                image: user.profilePicture,
                isNetworkImage: user.profilePicture.isNotEmpty,
                width: 50,
                height: 50,
                padding: 0,
              ),
              title: Text(
                user.fullName,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              subtitle: Text(
                '@${user.userName}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              // onTap: () => Get.to(() => OtherUserProfileScreen(userId: user.id)), // Navigation reserved for later
            );
          },
        );
      },
    );
  }

  Widget _buildPlacesList() {
    final placeController = Get.find<PlaceController>();

    return Obx(() {
      // Filter places by creator using the same logic as CreatorDetailsScreen
      final creatorPlaces = placeController.places
          .where((place) => place.userId == userId)
          .toList();

      if (creatorPlaces.isEmpty) {
        return Center(
          child: AppAnimationLoaderWidget(
            // text: 'No places found',
            text: txt.noPlacesFound,
            animation: AppImages.docerAnimation,
          ),
        );
      }

      return ListView.separated(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        itemCount: creatorPlaces.length,
        separatorBuilder: (_, __) =>
            const SizedBox(height: AppSizes.spaceBtwItems),
        itemBuilder: (_, index) {
          final place = creatorPlaces[index];
          final isCurrentUser =
              userId == AuthenticationRepository.instance.getUserID;

          return PlaceCard(
            place: place,
            showEditOptions: isCurrentUser,
            onEdit: () {
              if (isCurrentUser) {
                PlaceController.instance.initializeEditForm(place);
                Get.to(() => EditPlaceScreen(place: place));
              }
            },
            onDelete: () {
              if (isCurrentUser) {
                PlaceController.instance.deletePlaceWithConfirmation(place);
              }
            },
          );
        },
      );
    });
  }

  Widget _buildPostsList() {
    return FutureBuilder<List<PostModel>>(
      future: PostRepository.instance.fetchUserPosts(userId),
      builder: (context, snapshot) {
        final widget = AppCloudHelperFunctions.checkMultiRecordState(
          snapshot: snapshot,
          loader: AppAnimationLoaderWidget(
            // text: 'Loading posts...',
            text: txt.loading,
            animation: AppImages.docerAnimation,
          ),
        );
        if (widget != null) return widget;

        final posts = snapshot.data!;

        return ListView.separated(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          itemCount: posts.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppSizes.spaceBtwItems),
          itemBuilder: (_, index) => PostCard(post: posts[index]),
        );
      },
    );
  }
}
