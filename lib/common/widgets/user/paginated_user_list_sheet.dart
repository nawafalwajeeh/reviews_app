import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';

// Generic Fetch Callback: Support both DocumentSnapshot (cursor) and int (offset)
typedef FetchUsersCallback =
    Future<({List<UserModel> users, Object? nextCursor})> Function(
      Object? cursor,
    );

class PaginatedUserListSheet extends StatefulWidget {
  final String title;
  final FetchUsersCallback fetchUsers;
  final Stream<int>? countStream;
  final String? emptyMessage;
  final IconData? emptyIcon;
  final ScrollController?
  scrollController; // Passed from DraggableScrollableSheet

  const PaginatedUserListSheet({
    super.key,
    required this.title,
    required this.fetchUsers,
    this.countStream,
    this.emptyMessage,
    this.emptyIcon,
    this.scrollController,
  });

  @override
  State<PaginatedUserListSheet> createState() => _PaginatedUserListSheetState();
}

class _PaginatedUserListSheetState extends State<PaginatedUserListSheet> {
  final List<UserModel> _users = [];
  bool _isLoading = false;
  bool _hasMore = true;
  Object? _currentCursor;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    if (_isLoading || !_hasMore) return;

    if (mounted) {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final result = await widget.fetchUsers(_currentCursor);

      if (mounted) {
        setState(() {
          _users.addAll(result.users);
          _currentCursor = result.nextCursor;

          if (result.users.length < 10) {
            _hasMore = false;
          }
          if (result.users.isEmpty) _hasMore = false;

          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasMore = false;
        });
      }
      debugPrint('Error fetching users: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);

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
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),

          // Header
          _buildHeader(context, txt),
          const Divider(height: 1),

          // Content
          Expanded(
            child: _users.isEmpty && !_isLoading
                ? _buildEmptyState(context)
                : NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (!_isLoading &&
                          _hasMore &&
                          scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 200) {
                        _fetchUsers();
                      }
                      return false;
                    },
                    child: ListView.separated(
                      controller: widget.scrollController,
                      padding: const EdgeInsets.all(AppSizes.defaultSpace),
                      itemCount: _users.length + (_isLoading ? 1 : 0),
                      separatorBuilder: (_, __) => Divider(
                        height: 1,
                        color: Colors.grey.withValues(alpha: 0.1),
                      ),
                      itemBuilder: (_, index) {
                        if (index == _users.length) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(AppSizes.sm),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        return _buildUserItem(context, _users[index], txt);
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations txt) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (widget.countStream != null)
                StreamBuilder<int>(
                  stream: widget.countStream,
                  builder: (context, snapshot) {
                    final count = snapshot.data ?? 0;
                    return Text(
                      '$count ${txt.creators.toLowerCase()}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey),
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
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            widget.emptyIcon ?? Icons.group_off_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: AppSizes.md),
          Text(
            widget.emptyMessage ?? 'No users found',
            // widget.emptyMessage ??,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildUserItem(
    BuildContext context,
    UserModel user,
    AppLocalizations txt,
  ) {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    final isCurrentUser = user.id == currentUserId;
    final controller = CreatorsController.instance;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      onTap: () {
        if (!isCurrentUser) {
          Navigator.canPop(context) ? Navigator.pop(context) : null;
          Get.to(() => CreatorDetailsScreen(creator: user));
        }
      },
      leading: CircleAvatar(
        radius: 24,
        backgroundImage: user.profilePicture.isNotEmpty
            ? NetworkImage(user.profilePicture)
            : null,
        child: user.profilePicture.isEmpty
            ? Text(user.fullName.isEmpty ? '?' : user.fullName[0].toUpperCase())
            : null,
      ),
      title: Text(
        user.fullName,
        style: const TextStyle(fontWeight: FontWeight.w600),
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '@${user.userName}',
        style: TextStyle(color: Colors.grey.shade600),
      ),
      trailing: isCurrentUser
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                txt.you,
                style: const TextStyle(
                  color: Colors.green,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : Obx(() {
              final isFollowing = controller.followingStatus[user.id] ?? false;
              return ElevatedButton(
                onPressed: () => controller.toggleFollow(user.id!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFollowing
                      ? Colors.grey.shade300
                      : Colors.blue,
                  foregroundColor: isFollowing ? Colors.black : Colors.white,
                  minimumSize: const Size(80, 32),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                child: Text(
                  isFollowing ? txt.unfollow : txt.follow,
                  style: const TextStyle(fontSize: 12),
                ),
              );
            }),
    );
  }
}
