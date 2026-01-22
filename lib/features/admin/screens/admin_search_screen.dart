import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/admin/controllers/admin_content_controller.dart';
import 'package:reviews_app/features/admin/controllers/admin_user_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/features/admin/screens/widgets/report_card.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/features/admin/screens/widgets/admin_user_card.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/common/widgets/shimmers/list_tile_shimmer.dart';

class AdminSearchScreen extends StatefulWidget {
  final String initialQuery;
  const AdminSearchScreen({super.key, this.initialQuery = ''});

  @override
  State<AdminSearchScreen> createState() => _AdminSearchScreenState();
}

class _AdminSearchScreenState extends State<AdminSearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  final _contentController = Get.put(AdminContentController());
  final _userController = Get.put(AdminUserController());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController.text = widget.initialQuery;

    // Trigger initial search for "High-End Pro" immediate results
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performSearch(_searchController.text);
    });
  }

  void _performSearch(String query) {
    // Pro: Remove the empty check to allow "tapping search bar" to show everything immediately

    // Search Content
    _contentController.postSearchQuery.value = query;
    _contentController.placeSearchQuery.value = query;
    _contentController.refreshContent();

    // Search Users
    _userController.searchUsers(query);
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final dark = AppHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: TextField(
          controller: _searchController,
          autofocus: widget.initialQuery.isEmpty,
          onChanged: (value) {
            AppHelperFunctions.debounce('admin_search', () {
              _performSearch(value);
            }, duration: const Duration(milliseconds: 500));
          },
          onSubmitted: _performSearch,
          decoration: InputDecoration(
            hintText: loc.searchHint,
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Iconsax.close_circle),
              onPressed: () {
                _searchController.clear();
                _performSearch('');
              },
            ),
          ),
          style: TextStyle(color: dark ? Colors.white : Colors.black),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primaryColor,
          labelColor: dark ? Colors.white : Colors.black,
          tabs: [
            Tab(text: loc.places),
            Tab(text: loc.posts),
            Tab(text: loc.users),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPlacesTab(loc),
          _buildPostsTab(loc),
          _buildUsersTab(loc),
        ],
      ),
    );
  }

  Widget _buildPlacesTab(AppLocalizations loc) {
    return Obx(() {
      if (_contentController.isLoading.value) {
        return ListView.builder(
          shrinkWrap: true,
          itemCount: 5,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.all(AppSizes.defaultSpace),
            child: AppListTileShimmer(),
          ),
        );
      }
      if (_contentController.places.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.location_add, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(loc.noPlacesFound, style: const TextStyle(fontSize: 16)),
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace,
              vertical: AppSizes.md,
            ),
            child: Text(
              _searchController.text.isEmpty
                  ? loc.recentPlaces
                  : loc.searchResults,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.primaryColor),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ),
              itemCount: _contentController.places.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSizes.spaceBtwItems),
              itemBuilder: (context, index) {
                final place = _contentController.places[index];
                return ReportCard(
                  data: place.toJson(),
                  type: 'Place',
                  reportCount: place.reportCount,
                  isHidden: !(place.isVisibleToUsers ?? true),
                  onUnhide: () =>
                      _contentController.togglePlaceVisibility(place),
                  onHide: () => _contentController.togglePlaceVisibility(place),
                  onDelete: () => _contentController.deletePlace(
                    place.id,
                    ownerId: place.userId,
                  ),
                  onWarning: () => _showWarningDialog(
                    context,
                    place.userId,
                    'Place',
                    place.id,
                  ),
                  onViewDetails: () => Get.to(
                    () => CreatorDetailsScreen(
                      creator: UserModel.empty().copyWith(id: place.userId),
                    ),
                  ),
                  onReject: () => _contentController.rejectContent(
                    'Place',
                    place.id,
                    ownerId: place.userId,
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildPostsTab(AppLocalizations loc) {
    return Obx(() {
      if (_contentController.isLoading.value) {
        return ListView.builder(
          shrinkWrap: true,
          itemCount: 5,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.all(AppSizes.defaultSpace),
            child: AppListTileShimmer(),
          ),
        );
      }
      if (_contentController.posts.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.note_2, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(loc.noPostsFound, style: const TextStyle(fontSize: 16)),
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace,
              vertical: AppSizes.md,
            ),
            child: Text(
              _searchController.text.isEmpty
                  ? loc.recentPosts
                  : loc.searchResults,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.primaryColor),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ),
              itemCount: _contentController.posts.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(height: AppSizes.spaceBtwItems),
              itemBuilder: (context, index) {
                final post = _contentController.posts[index];
                return ReportCard(
                  data: post.toJson(),
                  type: 'Post',
                  reportCount: post.reportCount,
                  isHidden: !(post.isVisibleToUsers ?? true),
                  onUnhide: () => _contentController.togglePostVisibility(post),
                  onHide: () => _contentController.togglePostVisibility(post),
                  onDelete: () => _contentController.deletePost(
                    post.id,
                    ownerId: post.userId,
                  ),
                  onWarning: () =>
                      _showWarningDialog(context, post.userId, 'Post', post.id),
                  onViewDetails: () {},
                  onReject: () => _contentController.rejectContent(
                    'Post',
                    post.id,
                    ownerId: post.userId,
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildUsersTab(AppLocalizations loc) {
    return Obx(() {
      if (_userController.isLoading.value) {
        return ListView.builder(
          shrinkWrap: true,
          itemCount: 5,
          itemBuilder: (_, __) => const Padding(
            padding: EdgeInsets.all(AppSizes.defaultSpace),
            child: AppListTileShimmer(),
          ),
        );
      }
      if (_userController.users.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.user_search, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                loc.noUsersFound,
                style: TextStyle(color: Colors.grey[600], fontSize: 16),
              ),
              const SizedBox(height: 8),
              if (_searchController.text.isEmpty)
                Text(
                  loc.userSearchHint,
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
            ],
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace,
              vertical: AppSizes.md,
            ),
            child: Text(
              _searchController.text.isEmpty
                  ? loc.recentlyActiveUsers
                  : loc.searchResults,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(color: AppColors.primaryColor),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ),
              itemCount: _userController.users.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppSizes.spaceBtwItems),
              itemBuilder: (context, index) {
                final user = _userController.users[index];
                return AdminUserCard(user: user);
              },
            ),
          ),
        ],
      );
    });
  }

  void _showWarningDialog(
    BuildContext context,
    String userId,
    String type,
    String contentId,
  ) {
    final loc = AppLocalizations.of(context);
    if (userId.isEmpty) {
      AppLoaders.warningSnackBar(
        title: loc.noUserId,
        message: loc.cannotSendWarning,
      );
      return;
    }
    final textController = TextEditingController();
    Get.defaultDialog(
      title: loc.sendWarning,
      content: TextField(
        controller: textController,
        decoration: InputDecoration(hintText: loc.enterWarningMessage),
        maxLines: 3,
      ),
      confirm: ElevatedButton(
        onPressed: () async {
          if (textController.text.trim().isEmpty) {
            AppLoaders.warningSnackBar(
              title: loc.required,
              message: loc.enterMessage,
            );
            return;
          }
          Get.back();
          await _contentController.sendWarning(
            userId,
            textController.text.trim(),
            targetId: contentId,
            targetType: type,
          );
        },
        child: Text(loc.send),
      ),
      cancel: TextButton(onPressed: () => Get.back(), child: Text(loc.cancel)),
    );
  }
}
