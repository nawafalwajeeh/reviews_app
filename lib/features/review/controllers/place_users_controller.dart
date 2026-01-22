import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/common/widgets/user/paginated_user_list_sheet.dart';
import 'package:reviews_app/data/repositories/place/place_repository.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import '../models/place_interaction.dart';

class PlaceUsersController extends GetxController {
  final _db = FirebaseFirestore.instance;

  /// Get users who liked a place with timestamps
  Stream<List<PlaceInteraction>> getLikedUsersWithTimestamps(String placeId) {
    return _db
        .collection('Places')
        .doc(placeId)
        .collection('Likes')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return PlaceInteraction(
              userId: data['userId'] ?? '',
              userName: data['userName'] ?? 'User',
              userAvatar: data['userAvatar'] ?? '',
              timestamp: (data['timestamp'] as Timestamp).toDate(),
              formattedTime:
                  data['formattedTime'] ??
                  _formatTime((data['timestamp'] as Timestamp).toDate()),
              type: 'like',
            );
          }).toList();
        });
  }

  /// Get users who viewed a place with timestamps
  Stream<List<PlaceInteraction>> getViewedUsersWithTimestamps(String placeId) {
    return _db
        .collection('Places')
        .doc(placeId)
        .collection('Views')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            final data = doc.data();
            return PlaceInteraction(
              userId: data['userId'] ?? '',
              userName: data['userName'] ?? 'User',
              userAvatar: data['userAvatar'] ?? '',
              timestamp: (data['timestamp'] as Timestamp).toDate(),
              formattedTime:
                  data['formattedTime'] ??
                  _formatTime((data['timestamp'] as Timestamp).toDate()),
              type: 'view',
            );
          }).toList();
        });
  }

  /// Format time helper
  String _formatTime(DateTime date) {
    return AppLocalizations.of(Get.context!).formatTimeAgo(date);
  }

  /// Show liked users popup WITH TIMESTAMPS
  void showLikedUsersPopup(BuildContext context, String placeId) {
    final appLocalizations = AppLocalizations.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return SizedBox(
          height: MediaQuery.of(context).size.height * 0.8,
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appLocalizations.usersWhoLiked,
                          // 'Users who liked',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        StreamBuilder<int>(
                          stream: _db
                              .collection('Places')
                              .doc(placeId)
                              .collection('Likes')
                              .snapshots()
                              .map((snapshot) => snapshot.docs.length),
                          builder: (context, snapshot) {
                            final count = snapshot.data ?? 0;
                            return Text(
                              '$count ${appLocalizations.people}',
                              // '$count Poeple',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey.shade600),
                            );
                          },
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              // Users List
              Expanded(
                child: StreamBuilder<List<PlaceInteraction>>(
                  stream: getLikedUsersWithTimestamps(placeId),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          appLocalizations.errorLoadingUsers,
                          // 'error loading users',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_border,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: AppSizes.md),
                            Text(
                              appLocalizations.noLikesYet,
                              // 'No likes yet',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: AppSizes.sm),
                            Text(
                              appLocalizations.beTheFirstToLike,
                              // 'be The first to like',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      );
                    }

                    final interactions = snapshot.data!;

                    return ListView.separated(
                      padding: const EdgeInsets.all(AppSizes.md),
                      itemCount: interactions.length,
                      separatorBuilder: (context, index) =>
                          const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final interaction = interactions[index];
                        return ListTile(
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundImage: interaction.userAvatar.isNotEmpty
                                ? NetworkImage(interaction.userAvatar)
                                : null,
                            child: interaction.userAvatar.isEmpty
                                ? const Icon(Icons.person, size: 24)
                                : null,
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  interaction.userName,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Icon(
                                Icons.favorite,
                                color: Colors.pink.shade400,
                                size: 16,
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatTime(interaction.timestamp),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.grey.shade600),
                              ),
                              Text(
                                interaction.formattedTime,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Colors.grey.shade500,
                                      fontSize: 11,
                                    ),
                              ),
                            ],
                          ),
                          onTap: () {
                            // Optionally navigate to user profile
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Show viewed users popup (Paginated)
  void showViewedUsersPopup(BuildContext context, String placeId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          final txt = AppLocalizations.of(context);
          return PaginatedUserListSheet(
            title: txt.usersWhoViewed,
            scrollController: scrollController,
            countStream: _db
                .collection('Places')
                .doc(placeId)
                .collection('Views')
                .snapshots()
                .map((snapshot) => snapshot.docs.length),
            fetchUsers: (cursor) async {
              final doc = cursor as DocumentSnapshot?;
              final result = await PlaceRepository.instance
                  .fetchPlaceViewersPaginated(placeId, startAfter: doc);

              if (result.userIds.isEmpty) {
                return (users: <UserModel>[], nextCursor: null);
              }

              final users = await UserRepository.instance.fetchUsersByIds(
                result.userIds,
              );
              return (users: users, nextCursor: result.lastDoc);
            },
            emptyMessage: txt.noViewsYet,
            emptyIcon: Icons.visibility_off,
          );
        },
      ),
    );
  }
}
