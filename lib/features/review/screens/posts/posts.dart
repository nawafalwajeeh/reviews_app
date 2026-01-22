// screens/posts/posts_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/custom_search_bar.dart';
import 'package:reviews_app/common/widgets/headers/custom_header.dart'
    show CustomHeader;

import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';
import '../../controllers/post_controller.dart';
import '../gallery/gallery.dart';
import 'add_new_post.dart';
import 'package:reviews_app/utils/popups/guest_interceptor.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';

import '../../../../localization/app_localizations.dart';
import '../../controllers/creators_controller.dart';
import '../../../../common/widgets/post/post_card.dart';
import '../../../../common/widgets/post/small_post_card.dart';

class PostsScreen extends StatelessWidget {
  const PostsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PostController());
    final creatorsController = Get.put(CreatorsController());
    final dark = AppHelperFunctions.isDarkMode(context);
    final txt = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: dark ? AppColors.dark : AppColors.light,
      floatingActionButton: _buildFloatingActionButton(),
      body: RefreshIndicator(
        onRefresh: () async => await controller.fetchPosts(),
        child: CustomScrollView(
          controller: controller.scrollController,
          cacheExtent: 2000.0, // Preload content for smooth scrolling
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Modern Sticky Header
            SliverAppBar(
              pinned: true,
              floating: true,
              // expandedHeight: 160,
              expandedHeight: 120,
              backgroundColor: dark ? AppColors.dark : Colors.white,
              elevation: 0,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: dark
                          ? [
                              AppColors.dark,
                              AppColors.dark.withValues(alpha: 0.9),
                            ]
                          : [
                              AppColors.primaryColor.withValues(alpha: 0.05),
                              Colors.white,
                            ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  child: Column(
                    children: [
                      // Header - Note: This needs to adjust for system status bar height
                      CustomHeader(
                        title: txt.navigationPosts,
                        icon: Iconsax.image,
                        onPressed: () => Get.to(() => ImageGalleryScreen()),
                      ),

                      // Search Container & Layout Toggle
                      CustomSearchFieldWithUserAvatar(),
                      // const SizedBox(height: AppSizes.spaceBtwItems / 2),
                    ],
                  ),
                ),
              ),
            ),

            // Horizontal Creators Bar
            SliverToBoxAdapter(
              child: _buildCreatorsBar(
                context,
                controller,
                creatorsController,
                txt,
              ),
            ),

            // Dynamic Posts Layout (List or Grid)
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ),
              sliver: Obx(() {
                final filteredPosts = controller.getFilteredPosts();

                if (controller.isLoading.value && controller.allPosts.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: SizedBox(
                      height: 300,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  );
                }

                if (filteredPosts.isEmpty) {
                  if (controller.selectedCreatorId.value.isNotEmpty) {
                    return SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 50),
                        child: Center(
                          child: Column(
                            children: [
                              const Icon(
                                Iconsax.note_remove,
                                size: 60,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                txt.noPostsFromCreator,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              TextButton(
                                onPressed: () =>
                                    controller.clearCreatorFilter(),
                                child: Text(txt.clearFilter),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  return _buildEmptyState(context, txt);
                }

                if (controller.viewMode.value == PostViewMode.grid) {
                  // Beautiful Grid View
                  return SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: AppSizes.defaultSpace,
                          crossAxisSpacing: AppSizes.defaultSpace,
                          mainAxisExtent: 260, // Elegant height for small cards
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final post = filteredPosts[index];
                      return SmallPostCard(
                        post: post,
                        heroTag: 'post_grid_${post.id}',
                      );
                    }, childCount: filteredPosts.length),
                  );
                } else {
                  // Original BELOVED List View
                  return SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        if (index >= filteredPosts.length) {
                          return controller.isLoadingMore.value
                              ? const Padding(
                                  padding: EdgeInsets.all(
                                    AppSizes.defaultSpace,
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : const SizedBox.shrink();
                        }

                        final post = filteredPosts[index];
                        return PostCard(
                          post: post,
                          heroTag: 'post_list_${post.id}',
                        );
                      },
                      childCount:
                          filteredPosts.length +
                          (controller.isLoadingMore.value ? 1 : 0),
                    ),
                  );
                }
              }),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: AppSizes.spaceBtwSections * 3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () {
        if (AuthenticationRepository.instance.isGuestUser) {
          AppGuestInterceptor.showSignInPrompt();
        } else {
          Get.to(() => const CreatePostScreen());
        }
      },
      backgroundColor: AppColors.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
      elevation: 8,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [
              AppColors.primaryColor,
              AppColors.primaryColor.withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations txt) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(top: 100),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.1),
                    AppColors.primaryColor.withValues(alpha: 0.05),
                  ],
                ),
              ),
              child: Icon(
                Iconsax.message_text,
                size: 48,
                color: AppColors.primaryColor,
              ),
            ),
            const SizedBox(height: AppSizes.lg),
            Text(
              txt.noPostsYet,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSizes.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                txt.beTheFirstToPost,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey.shade600),
              ),
            ),
            const SizedBox(height: AppSizes.xl),
            ElevatedButton(
              onPressed: () {
                if (AuthenticationRepository.instance.isGuestUser) {
                  AppGuestInterceptor.showSignInPrompt();
                } else {
                  Get.to(() => const CreatePostScreen());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 20),
                  const SizedBox(width: 8),
                  Text(txt.createFirstPost),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreatorsBar(
    BuildContext context,
    PostController controller,
    CreatorsController creatorsController,
    AppLocalizations txt,
  ) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.defaultSpace,
            AppSizes.md,
            AppSizes.defaultSpace,
            AppSizes.sm,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                txt.topCreators,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),

              Row(
                children: [
                  Obx(
                    () => IconButton(
                      onPressed: () => controller.toggleViewMode(),
                      icon: Icon(
                        controller.viewMode.value == PostViewMode.list
                            ? Iconsax.grid_1
                            : Iconsax.row_vertical,
                        color: isDark
                            ? AppColors.white
                            : AppColors.primaryColor,
                      ),
                      tooltip: controller.viewMode.value == PostViewMode.list
                          ? 'Switch to Grid'
                          : 'Switch to List',
                    ),
                  ),

                  IconButton(
                    onPressed: () => _showCreatorsFilterBottomSheet(
                      context,
                      controller,
                      creatorsController,
                      txt,
                    ),
                    icon: const Icon(Iconsax.filter_search),
                    // iconSize: 20,
                    color: isDark ? AppColors.white : AppColors.primaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),

        //       SizedBox(
        //         height: 100,
        //         child: Obx(
        //           () => ListView.builder(
        //             padding: const EdgeInsets.symmetric(
        //               horizontal: AppSizes.defaultSpace - 8,
        //             ),
        //             scrollDirection: Axis.horizontal,
        //             itemCount: creatorsController.allCreators.length + 1,
        //             itemBuilder: (context, index) {
        //               if (index == 0) {
        //                 // "All" button
        //                 final isSelected = controller.selectedCreatorId.value.isEmpty;
        //                 return _buildCreatorAvatar(
        //                   context: context,
        //                   // name: txt.all,
        //                   name: 'All',
        //                   isSelected: isSelected,
        //                   onTap: () => controller.clearCreatorFilter(),
        //                 );
        //               }

        //               final creator = creatorsController.allCreators[index - 1];
        //               final isSelected =
        //                   controller.selectedCreatorId.value == creator.id;
        //               // controller.isAvatarSelected.value = isSelected;
        //               return _buildCreatorAvatar(
        //                 context: context,
        //                 name: creator.fullName.split(' ').first,
        //                 imageUrl: creator.profilePicture,
        //                 isSelected: isSelected,
        //                 onTap: () => controller.setCreatorFilter(creator.id!),
        //               );
        //             },
        //           ),
        //         ),
        //       ),
        //       const SizedBox(height: AppSizes.sm),
        //     ],
        //   );
        // }
        SizedBox(
          height: 100,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace - 8,
            ),
            scrollDirection: Axis.horizontal,
            itemCount: creatorsController.allCreators.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Obx(() {
                  final isSelected = controller.selectedCreatorId.value.isEmpty;
                  return _buildCreatorAvatar(
                    context: context,
                    // name: 'All',
                    name: txt.all,
                    isSelected: isSelected,
                    onTap: () => controller.clearCreatorFilter(),
                  );
                });
              }

              final creator = creatorsController.allCreators[index - 1];

              // Badge for top creators (top 3 or those in topCreators list)
              final isTopMaker =
                  (index - 1) < 3 ||
                  creatorsController.topCreators.any(
                    (tc) => tc.id == creator.id,
                  );

              return Obx(() {
                final isSelected =
                    controller.selectedCreatorId.value == creator.id;
                return _buildCreatorAvatar(
                  context: context,
                  name: creator.fullName.split(' ').first,
                  imageUrl: creator.profilePicture,
                  isSelected: isSelected,
                  onTap: () => controller.setCreatorFilter(creator.id!),
                  isTopMaker: isTopMaker,
                );
              });
            },
          ),
        ),
        const SizedBox(height: AppSizes.sm),
      ],
    );
  }

  Widget _buildCreatorAvatar({
    required BuildContext context,
    required String name,
    String? imageUrl,
    required bool isSelected,
    required VoidCallback onTap,
    bool isTopMaker = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primaryColor
                          : Colors.transparent,
                      width: 2.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.primaryColor.withValues(
                      alpha: 0.1,
                    ),
                    backgroundImage: imageUrl != null && imageUrl.isNotEmpty
                        ? CachedNetworkImageProvider(imageUrl)
                        : null,
                    child: imageUrl == null || imageUrl.isEmpty
                        ? const Icon(Iconsax.user, size: 24)
                        : null,
                  ),
                ),
                if (isTopMaker)
                  Positioned(
                    top: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.amber,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AppColors.primaryColor : Colors.grey[600],
              ),

              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showCreatorsFilterBottomSheet(
    BuildContext context,
    PostController controller,
    CreatorsController creatorsController,
    AppLocalizations txt,
  ) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final isArabic = Get.locale?.languageCode == 'ar';

    // Clear search when opening
    creatorsController.clearSearch();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: dark ? AppColors.dark : Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppSizes.cardRadiusLg),
            ),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2.5),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.defaultSpace,
                  AppSizes.defaultSpace,
                  AppSizes.defaultSpace,
                  8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      txt.filterByCreator,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.defaultSpace,
                  vertical: 8,
                ),
                child: TextField(
                  controller: creatorsController.searchController,
                  onChanged: (value) =>
                      creatorsController.searchCreators(value),
                  decoration: InputDecoration(
                    hintText: txt.searchCreatorsHint,
                    prefixIcon: const Icon(Iconsax.search_normal),
                    suffixIcon: Obx(
                      () => creatorsController.searchQuery.value.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => creatorsController.clearSearch(),
                            )
                          : const SizedBox.shrink(),
                    ),
                    filled: true,
                    fillColor: dark
                        ? AppColors.darkerGrey
                        : AppColors.grey.withValues(alpha: 0.5),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppSizes.inputFieldRadius,
                      ),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 16,
                    ),
                  ),
                ),
              ),

              // Clear Filter Button
              Obx(
                () => controller.selectedCreatorId.value.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.defaultSpace,
                        ),
                        child: Align(
                          alignment: isArabic
                              ? Alignment.centerLeft
                              : Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: () {
                              controller.clearCreatorFilter();
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.filter_list_off, size: 18),
                            label: Text(txt.clearFilter),
                          ),
                        ),
                      )
                    : const SizedBox(height: 8),
              ),

              // Creators List
              Expanded(
                child: Obx(() {
                  final list = creatorsController.searchQuery.value.isEmpty
                      ? creatorsController.allCreators
                      : creatorsController.filteredCreators;

                  if (list.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Iconsax.user_remove,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            txt.noCreatorsFound,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(
                      AppSizes.defaultSpace,
                      8,
                      AppSizes.defaultSpace,
                      AppSizes.defaultSpace,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 24,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.82,
                        ),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final creator = list[index];
                      final isSelected =
                          controller.selectedCreatorId.value == creator.id;

                      // Badge for top creators (top 3 or those in topCreators list)
                      final isTopMaker =
                          index < 3 ||
                          creatorsController.topCreators.any(
                            (tc) => tc.id == creator.id,
                          );

                      return _buildCreatorAvatar(
                        context: context,
                        name: creator.fullName,
                        imageUrl: creator.profilePicture,
                        isSelected: isSelected,
                        onTap: () {
                          controller.setCreatorFilter(creator.id!);
                          Navigator.pop(context);
                        },
                        isTopMaker: isTopMaker,
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- HELPERS ---
}
