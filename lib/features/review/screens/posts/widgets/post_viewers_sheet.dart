import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:reviews_app/common/widgets/user/paginated_user_list_sheet.dart';
import 'package:reviews_app/data/repositories/post/post_repository.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';

class PostViewersSheet extends StatelessWidget {
  final String postId;

  const PostViewersSheet({super.key, required this.postId});

  static void show(BuildContext context, String postId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return PostViewersSheet(
            postId: postId,
          )._buildSheet(context, scrollController);
        },
      ),
    );
  }

  // Helper to allow static show to use DraggableScrollableSheet builder correctly
  // properly we should pass scrollController to PaginatedUserListSheet
  Widget _buildSheet(BuildContext context, ScrollController scrollController) {
    final txt = AppLocalizations.of(context);

    return PaginatedUserListSheet(
      title: txt.views, // "Views"
      scrollController: scrollController,
      fetchUsers: (cursor) async {
        final doc = cursor as DocumentSnapshot?;
        final result = await PostRepository.instance.fetchPostViewersPaginated(
          postId,
          startAfter: doc,
        );

        if (result.userIds.isEmpty) {
          return (users: <UserModel>[], nextCursor: null);
        }

        final users = await UserRepository.instance.fetchUsersByIds(
          result.userIds,
        );
        return (users: users, nextCursor: result.lastDoc);
      },
      emptyMessage: txt.noViewsYet,
      emptyIcon: Icons.remove_red_eye_outlined,
    );
  }

  // Fallback build if instantiated directly (though show() is preferred)
  @override
  Widget build(BuildContext context) {
    // In case it's used as a widget directly not in sheet (unlikely for sheet widget)
    return Container();
  }
}
