import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/admin/controllers/admin_content_controller.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/features/review/screens/posts/widgets/post_detail_sheet.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/localization/app_localizations.dart';

import '../../review/models/place_model.dart';
import '../../review/models/post_model.dart';

class ContentManagementScreen extends StatefulWidget {
  final String? initialSearch;
  final int initialTab;
  const ContentManagementScreen({
    super.key,
    this.initialSearch,
    this.initialTab = 0,
  });

  @override
  State<ContentManagementScreen> createState() =>
      _ContentManagementScreenState();
}

class _ContentManagementScreenState extends State<ContentManagementScreen>
    with SingleTickerProviderStateMixin {
  // Scroll Controllers for pagination
  final postScrollController = ScrollController();
  final placeScrollController = ScrollController();
  final controller = Get.put(AdminContentController());
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );

    // Handle initial search
    if (widget.initialSearch != null && widget.initialSearch!.isNotEmpty) {
      if (widget.initialTab == 0) {
        controller.postSearchQuery.value = widget.initialSearch!;
      } else {
        controller.placeSearchQuery.value = widget.initialSearch!;
      }
      // Trigger initial load with search
      controller.refreshContent();
    }

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        // Trigger a rebuild or update internal state if needed
        setState(() {}); // Required because Obx might not track tab switch
      }
    });

    // Scroll Listeners
    postScrollController.addListener(() {
      if (postScrollController.position.pixels >=
          postScrollController.position.maxScrollExtent * 0.9) {
        controller.loadMorePosts();
      }
    });

    placeScrollController.addListener(() {
      if (placeScrollController.position.pixels >=
          placeScrollController.position.maxScrollExtent * 0.9) {
        controller.loadMorePlaces();
      }
    });
  }

  @override
  void dispose() {
    postScrollController.dispose();
    placeScrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final userController = UserController.instance;
    final isSuperAdmin = userController.user.value.role == 'superAdmin';
    final txt = AppLocalizations.of(context);

    // Only Super Admin can access
    if (!isSuperAdmin) {
      return Scaffold(
        appBar: const CustomAppBar(showBackArrow: true),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.lock, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                txt.superAdminAccessRequired,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(txt.contentManagement),
        actions: [
          IconButton(
            onPressed: () => controller.refreshContent(),
            icon: const Icon(Iconsax.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            color: dark ? AppColors.dark : Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppColors.primaryColor,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primaryColor,
              tabs: [
                Tab(
                  text: txt.posts,
                  icon: const Icon(Iconsax.document_text, size: 20),
                ),
                Tab(
                  text: txt.places,
                  icon: const Icon(Iconsax.building, size: 20),
                ),
              ],
            ),
          ),

          // Search Bar (Pro Feature)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace,
              vertical: AppSizes.sm,
            ),
            child: Column(
              children: [
                TextField(
                  onChanged: (value) {
                    // Debounced Search - High End Pro Developer Implementation
                    AppHelperFunctions.debounce('admin_search', () {
                      // We need to know which tab is active
                      if (_tabController.index == 0) {
                        controller.postSearchQuery.value = value;
                        controller
                            .refreshContent(); // Triggers _fetchInitialPosts with filter
                      } else {
                        controller.placeSearchQuery.value = value;
                        controller.refreshContent();
                      }
                    }, duration: const Duration(milliseconds: 500));
                  },
                  decoration: InputDecoration(
                    hintText: txt.searchByTitle,
                    prefixIcon: const Icon(Iconsax.search_normal, size: 20),
                    suffixIcon: IconButton(
                      icon: const Icon(Iconsax.close_circle, size: 18),
                      onPressed: () {
                        // Clear and refresh
                        controller.postSearchQuery.value = '';
                        controller.placeSearchQuery.value = '';
                        controller.refreshContent();
                      },
                    ),
                    filled: true,
                    fillColor: dark
                        ? AppColors.darkContainer
                        : AppColors.lightContainer,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.sm),

                // Visibility Filters (Chips)
                Obx(() {
                  final isPostTab = _tabController.index == 0;
                  final currentFilter = isPostTab
                      ? controller.postVisibilityFilter.value
                      : controller.placeVisibilityFilter.value;

                  return Row(
                    children: [
                      _buildFilterChip(
                        context: context,
                        label: txt.visibilityAll,
                        isSelected:
                            currentFilter == ContentVisibilityFilter.all,
                        onSelected: (selected) {
                          if (selected) {
                            if (isPostTab) {
                              controller.postVisibilityFilter.value =
                                  ContentVisibilityFilter.all;
                            } else {
                              controller.placeVisibilityFilter.value =
                                  ContentVisibilityFilter.all;
                            }
                            controller.refreshContent();
                          }
                        },
                      ),
                      const SizedBox(width: AppSizes.xs),
                      _buildFilterChip(
                        context: context,
                        label: txt.visibilityHidden,
                        isSelected:
                            currentFilter == ContentVisibilityFilter.hidden,
                        onSelected: (selected) {
                          if (selected) {
                            if (isPostTab) {
                              controller.postVisibilityFilter.value =
                                  ContentVisibilityFilter.hidden;
                            } else {
                              controller.placeVisibilityFilter.value =
                                  ContentVisibilityFilter.hidden;
                            }
                            controller.refreshContent();
                          }
                        },
                      ),
                      const SizedBox(width: AppSizes.xs),
                      _buildFilterChip(
                        context: context,
                        label: txt.visibilityVisible,
                        isSelected:
                            currentFilter == ContentVisibilityFilter.visible,
                        onSelected: (selected) {
                          if (selected) {
                            if (isPostTab) {
                              controller.postVisibilityFilter.value =
                                  ContentVisibilityFilter.visible;
                            } else {
                              controller.placeVisibilityFilter.value =
                                  ContentVisibilityFilter.visible;
                            }
                            controller.refreshContent();
                          }
                        },
                      ),
                    ],
                  );
                }),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Posts Tab
                Obx(() {
                  if (controller.isLoading.value && controller.posts.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.posts.isEmpty) {
                    return Center(child: Text(txt.noPostsFound));
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshContent,
                    child: ListView.builder(
                      controller: postScrollController,
                      padding: const EdgeInsets.all(AppSizes.defaultSpace),
                      itemCount: controller.posts.length + 1,
                      itemBuilder: (context, index) {
                        if (index == controller.posts.length) {
                          return Obx(
                            () => controller.isPostsLoadingMore.value
                                ? const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          );
                        }
                        final post = controller.posts[index];
                        return _buildPostCard(context, post, controller);
                      },
                    ),
                  );
                }),

                // Places Tab
                Obx(() {
                  if (controller.isLoading.value && controller.places.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.places.isEmpty) {
                    return Center(child: Text(txt.noPlacesFound));
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshContent,
                    child: ListView.builder(
                      controller: placeScrollController,
                      padding: const EdgeInsets.all(AppSizes.defaultSpace),
                      itemCount: controller.places.length + 1,
                      itemBuilder: (context, index) {
                        if (index == controller.places.length) {
                          return Obx(
                            () => controller.isPlacesLoadingMore.value
                                ? const Padding(
                                    padding: EdgeInsets.all(16.0),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          );
                        }
                        final place = controller.places[index];
                        return _buildPlaceCard(context, place, controller);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostCard(
    BuildContext context,
    PostModel post,
    AdminContentController controller,
  ) {
    final isVisible = post.isVisibleToUsers ?? true;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.md),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: post.images.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(post.images[0]),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: Colors.grey[300],
              ),
              child: post.images.isEmpty ? const Icon(Iconsax.image) : null,
            ),
            title: Text(
              post.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  post.categories.join(", "),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundImage: post.userAvatar.isNotEmpty
                          ? NetworkImage(post.userAvatar)
                          : null,
                      child: post.userAvatar.isEmpty
                          ? const Icon(Icons.person, size: 10)
                          : null,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        txt.byUserName(post.userName),
                        style: Theme.of(context).textTheme.labelMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            onTap: () {
              final postController = Get.put(PostController());
              Get.to(
                () => Scaffold(
                  backgroundColor: Colors.black,
                  body: PostDetailSheet(post: post, controller: postController),
                ),
              );
            },
          ),
          Container(
            padding: const EdgeInsets.all(AppSizes.sm),
            decoration: BoxDecoration(
              color: isVisible
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.red.withValues(alpha: 0.1),
              border: Border(
                top: BorderSide(
                  color: isVisible ? Colors.green : Colors.red,
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      isVisible ? Iconsax.eye : Iconsax.eye_slash,
                      color: isVisible ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isVisible ? txt.visibilityVisible : txt.visibilityHidden,
                      style: TextStyle(
                        color: isVisible ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          final postController = Get.put(PostController());
                          Get.to(
                            () => Scaffold(
                              backgroundColor: Colors.black,
                              body: PostDetailSheet(
                                post: post,
                                controller: postController,
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Iconsax.document_text, size: 16),
                        label: Text(txt.view),
                      ),
                      TextButton.icon(
                        onPressed: () => _showWarningDialog(
                          context,
                          post.userId,
                          controller,
                        ),
                        icon: const Icon(
                          Iconsax.warning_2,
                          size: 16,
                          color: Colors.orange,
                        ),
                        label: Text(
                          txt.warn,
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => controller.togglePostVisibility(post),
                        icon: Icon(
                          isVisible ? Iconsax.eye_slash : Iconsax.eye,
                          size: 16,
                        ),
                        label: Text(isVisible ? txt.hide : txt.show),
                        style: TextButton.styleFrom(
                          foregroundColor: isVisible
                              ? Colors.red
                              : Colors.green,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _confirmDelete(
                          Get.context!,
                          txt.post,
                          () => controller.deletePost(
                            post.id,
                            ownerId: post.userId,
                          ),
                        ),
                        icon: const Icon(
                          Iconsax.trash,
                          color: Colors.red,
                          size: 20,
                        ),
                        tooltip: txt.deleteTypeConfirmTitle(txt.post),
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
  }

  Widget _buildPlaceCard(
    BuildContext context,
    PlaceModel place,
    AdminContentController controller,
  ) {
    final isVisible = place.isVisibleToUsers ?? true;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSizes.md),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            leading: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                image: place.thumbnail.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(place.thumbnail),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: Colors.grey[300],
              ),
              child: place.thumbnail.isEmpty
                  ? const Icon(Iconsax.building)
                  : null,
            ),
            title: Text(
              place.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${place.categoryId} • ${place.address.city}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundImage: place.creatorAvatarUrl.isNotEmpty
                          ? NetworkImage(place.creatorAvatarUrl)
                          : null,
                      child: place.creatorAvatarUrl.isEmpty
                          ? const Icon(Icons.person, size: 10)
                          : null,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        txt.byUserName(place.creatorName),
                        style: Theme.of(context).textTheme.labelMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            onTap: () => Get.to(() => PlaceDetailsScreen(place: place)),
          ),
          Container(
            padding: const EdgeInsets.all(AppSizes.sm),
            decoration: BoxDecoration(
              color: isVisible
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.red.withValues(alpha: 0.1),
              border: Border(
                top: BorderSide(
                  color: isVisible ? Colors.green : Colors.red,
                  width: 2,
                ),
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(
                      isVisible ? Iconsax.eye : Iconsax.eye_slash,
                      color: isVisible ? Colors.green : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isVisible ? txt.visibilityVisible : txt.visibilityHidden,
                      style: TextStyle(
                        color: isVisible ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      TextButton.icon(
                        onPressed: () =>
                            Get.to(() => PlaceDetailsScreen(place: place)),
                        icon: const Icon(Iconsax.document_text, size: 16),
                        label: Text(txt.view),
                      ),
                      TextButton.icon(
                        onPressed: () => _showWarningDialog(
                          context,
                          place.userId,
                          controller,
                        ),
                        icon: const Icon(
                          Iconsax.warning_2,
                          size: 16,
                          color: Colors.orange,
                        ),
                        label: Text(
                          txt.warn,
                          style: const TextStyle(color: Colors.orange),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            controller.togglePlaceVisibility(place),
                        icon: Icon(
                          isVisible ? Iconsax.eye_slash : Iconsax.eye,
                          size: 16,
                        ),
                        label: Text(isVisible ? txt.hide : txt.show),
                        style: TextButton.styleFrom(
                          foregroundColor: isVisible
                              ? Colors.red
                              : Colors.green,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _confirmDelete(
                          Get.context!,
                          txt.place,
                          () => controller.deletePlace(
                            place.id,
                            ownerId: place.userId,
                          ),
                        ),
                        icon: const Icon(
                          Iconsax.trash,
                          color: Colors.red,
                          size: 20,
                        ),
                        tooltip: txt.deleteTypeConfirmTitle(txt.place),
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
  }

  void _confirmDelete(
    BuildContext context,
    String type,
    VoidCallback onDelete,
  ) {
    Get.defaultDialog(
      title: txt.deleteTypeConfirmTitle(type),
      middleText: txt.deleteTypeConfirmMessage(type),
      textConfirm: txt.delete,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back();
        onDelete();
      },
      onCancel: () => Get.back(),
    );
  }

  void _showWarningDialog(
    BuildContext context,
    String userId,
    AdminContentController controller,
  ) {
    final titleController = TextEditingController();
    final messageController = TextEditingController();

    Get.defaultDialog(
      title: txt.sendWarning,
      content: Column(
        children: [
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: txt.warningTitle,
              hintText: txt.warningTitleHint,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: messageController,
            decoration: InputDecoration(
              labelText: txt.message,
              hintText: txt.warningMessageHint,
            ),
            maxLines: 3,
          ),
        ],
      ),
      textConfirm: txt.send,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      buttonColor: Colors.orange,
      onConfirm: () {
        if (titleController.text.isNotEmpty &&
            messageController.text.isNotEmpty) {
          Get.back();
          controller.sendNotificationToUser(
            userId: userId,
            title: titleController.text,
            body: messageController.text,
            type: 'admin_warning',
          );
        } else {
          AppLoaders.warningSnackBar(
            title: txt.requiredFields,
            message: txt.warningMessageHint,
          );
        }
      },
    );
  }

  Widget _buildFilterChip({
    required BuildContext context,
    required String label,
    required bool isSelected,
    required Function(bool) onSelected,
  }) {
    final dark = AppHelperFunctions.isDarkMode(context);
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          color: isSelected
              ? Colors.white
              : (dark ? Colors.white : Colors.black),
          fontSize: 12,
        ),
      ),
      selected: isSelected,
      onSelected: onSelected,
      selectedColor: AppColors.primaryColor,
      backgroundColor: dark ? AppColors.darkContainer : Colors.grey[200],
      checkmarkColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? AppColors.primaryColor : Colors.transparent,
        ),
      ),
    );
  }
}
