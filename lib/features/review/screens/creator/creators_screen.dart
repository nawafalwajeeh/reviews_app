import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../../common/widgets/texts/section_heading.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../utils/constants/enums.dart';
import '../../../chat/screens/chat_list_screen.dart';
import '../../../personalization/models/user_model.dart';
import '../../controllers/creators_controller.dart';
import 'creator_details.dart';
import 'package:reviews_app/common/widgets/animations/scale_button.dart';

class CreatorsScreen extends StatelessWidget {
  const CreatorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // final controller = Get.put(CreatorsController());
    final controller = CreatorsController.instance;
    final dark = AppHelperFunctions.isDarkMode(context);
    final txt = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(title: Text(txt.creators), showBackArrow: true),
      body: RefreshIndicator(
        onRefresh: () => controller.refresh(),
        child: CustomScrollView(
          controller: controller.creatorsScrollController,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Search Bar
                    _buildSearchBar(context, controller, dark),
                    const SizedBox(height: AppSizes.spaceBtwSections),

                    /// Category Filter Chips
                    _buildCategoryFilter(controller, dark),
                    const SizedBox(height: AppSizes.spaceBtwSections),

                    /// Top Creators Section
                    _buildTopCreatorsSection(context, txt, dark, controller),
                  ],
                ),
              ),
            ),

            /// All Creators Grid
            _buildAllCreatorsGrid(context, txt, dark, controller),

            /// Bottom Loader
            Obx(() {
              if (controller.isLoadingMoreCreators.value) {
                return const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              }
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      // floatingActionButton: AppCircularIcon(
      //   height: 50,
      //   width: 50,
      //   // icon: Icons.chat,

      //   backgroundColor: Colors.blue[100],
      //   color: Colors.blue,
      //   size: AppSizes.iconLg,
      //   onPressed: () => Get.to(() => const ChatListScreen()),
      // ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => const ChatListScreen()),
        backgroundColor: AppColors.primaryColor,
        child: const Icon(Iconsax.message_add, color: Colors.white),
      ),
    );
  }

  /// Search Bar Widget
  Widget _buildSearchBar(
    BuildContext context,
    CreatorsController controller,
    bool dark,
  ) {
    return SizedBox(
      height: 50,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
        decoration: BoxDecoration(
          color: dark ? AppColors.darkGrey : AppColors.light,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          border: Border.all(color: dark ? AppColors.darkGrey : AppColors.grey),
        ),
        child: Row(
          children: [
            Icon(
              Iconsax.search_normal,
              color: dark ? AppColors.lightGrey : AppColors.darkerGrey,
            ),
            const SizedBox(width: AppSizes.md),
            Expanded(
              child: TextField(
                controller: controller.searchController,
                onChanged: controller.searchCreators,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  // hintText: 'Search creators...',
                  hintText: txt.search,
                  hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: dark ? AppColors.lightGrey : AppColors.darkerGrey,
                  ),
                ),
              ),
            ),
            Obx(
              () => controller.searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(
                        Iconsax.close_circle,
                        color: dark
                            ? AppColors.lightGrey
                            : AppColors.darkerGrey,
                      ),
                      onPressed: controller.clearSearch,
                    )
                  : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  /// Category Filter Chips
  Widget _buildCategoryFilter(CreatorsController controller, bool dark) {
    final categories = [
      // {'label': 'All', 'value': ''},
      // {'label': 'Top Rated', 'value': 'top_rated'},
      // {'label': 'Most Followers', 'value': 'most_followers'},
      // {'label': 'Most Places', 'value': 'most_places'},
      // {'label': 'Newest', 'value': 'newest'},
      {'label': txt.topRated, 'value': 'top_rated'},
      {'label': txt.mostFollowers, 'value': 'most_followers'},
      {'label': txt.mostPlaces, 'value': 'most_places'},
      {'label': txt.newest, 'value': 'newest'},
    ];

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: categories.map((category) {
          return Padding(
            padding: const EdgeInsets.only(right: AppSizes.sm),
            child: ChoiceChip(
              label: Text(category['label']!),
              selected: controller.selectedCategory.value == category['value'],
              onSelected: (_) =>
                  controller.filterByCategory(category['value']!),
              selectedColor: AppColors.primaryColor,
              labelStyle: TextStyle(
                color: controller.selectedCategory.value == category['value']
                    ? Colors.white
                    : dark
                    ? AppColors.white
                    : AppColors.dark,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  /// Top Creators Section
  Widget _buildTopCreatorsSection(
    BuildContext context,
    AppLocalizations txt,
    bool dark,
    CreatorsController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Section Header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // AppSectionHeading(title: 'Top Creators', showActionButton: false),
            AppSectionHeading(title: txt.topCreators, showActionButton: false),
            GestureDetector(
              onTap: () => _showSortOptions(context, controller),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.xs,
                ),
                decoration: BoxDecoration(
                  color: dark ? AppColors.dark : AppColors.grey,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                ),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.sort,
                      size: 16,
                      color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                    ),
                    const SizedBox(width: AppSizes.xs),
                    Text(
                      // 'Sort by',
                      txt.sortBy,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceBtwItems),

        /// Top Creators Horizontal List
        Obx(() {
          if (controller.isLoading.value && controller.topCreators.isEmpty) {
            return SizedBox(
              height: 220,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: 4,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSizes.spaceBtwItems),
                itemBuilder: (_, __) =>
                    SizedBox(width: 160, child: const CreatorCardShimmer()),
              ),
            );
          }

          if (controller.topCreators.isEmpty) {
            return SizedBox(
              height: 150,
              child: Container(
                decoration: BoxDecoration(
                  color: dark ? AppColors.dark : AppColors.light,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                ),
                child: Center(
                  child: Text(
                    // 'No top creators found',
                    txt.noDataFound,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                    ),
                  ),
                ),
              ),
            );
          }

          return SizedBox(
            height: 220,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: controller.topCreators.length,
              separatorBuilder: (_, __) =>
                  const SizedBox(width: AppSizes.spaceBtwItems),
              itemBuilder: (_, index) {
                final creator = controller.topCreators[index];
                return SizedBox(
                  width: 160,
                  child: _buildTopCreatorCard(
                    context,
                    creator,
                    dark,
                    controller,
                  ),
                );
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCreatorCardShimmer() {
    return Container(
      width: 160,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
      ),
      child: Column(
        children: [
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppSizes.cardRadiusLg),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 80, height: 16, color: Colors.grey.shade300),
                const SizedBox(height: 8),
                Container(width: 60, height: 12, color: Colors.grey.shade300),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 12,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 40,
                      height: 12,
                      color: Colors.grey.shade300,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// All Creators Grid
  SliverPadding _buildAllCreatorsGrid(
    BuildContext context,
    AppLocalizations txt,
    bool dark,
    CreatorsController controller,
  ) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.defaultSpace,
        0,
        AppSizes.defaultSpace,
        AppSizes.defaultSpace,
      ),
      sliver: Obx(() {
        // Get the current list of creators
        final creators = controller.searchQuery.isNotEmpty
            ? controller.filteredCreators
            : (controller.selectedCategory.value.isNotEmpty
                  ? controller.filteredCreators
                  : controller.allCreators);

        // Check if loading
        if (controller.isLoading.value && creators.isEmpty) {
          return SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppSizes.spaceBtwItems,
              mainAxisSpacing: AppSizes.spaceBtwItems,
              childAspectRatio: 0.75,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) => _buildCreatorCardShimmer(),
              childCount: 6,
            ),
          );
        }

        // Check if empty
        if (creators.isEmpty) {
          return SliverToBoxAdapter(
            child: Container(
              height: 200,
              margin: const EdgeInsets.symmetric(
                vertical: AppSizes.spaceBtwSections,
              ),
              decoration: BoxDecoration(
                color: dark ? AppColors.dark : AppColors.light,
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Iconsax.people,
                      size: 48,
                      color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                    ),
                    const SizedBox(height: AppSizes.md),
                    Text(
                      // 'No creators found',
                      txt.noCreatorsFound,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Show creators grid
        return SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: AppSizes.spaceBtwItems,
            mainAxisSpacing: AppSizes.spaceBtwItems,
            childAspectRatio: 0.75,
          ),
          delegate: SliverChildBuilderDelegate((context, index) {
            if (index < creators.length) {
              final creator = creators[index];
              return _buildCreatorCard(context, creator, dark, controller);
            }
            return null;
          }, childCount: creators.length),
        );
      }),
    );
  }

  /// Top Creator Card Widget
  Widget _buildTopCreatorCard(
    BuildContext context,
    UserModel creator,
    bool dark,
    CreatorsController controller,
  ) {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    final isCurrentUser = creator.id == currentUserId;

    return ScaleButton(
      onPressed: () => _showCreatorDetails(context, creator, controller),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? AppColors.darkGrey : Colors.white,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.3 : 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Avatar with Gradient Border
                GestureDetector(
                  onTap: () => _showAvatarDialog(context, creator),
                  child: Container(
                    height: 120,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppSizes.cardRadiusLg),
                      ),
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          AppColors.primaryColor.withValues(alpha: 0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Hero(
                          tag: 'creator_avatar_${creator.id}',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(40),
                            child: creator.profilePicture.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: creator.profilePicture,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        _buildPlaceholderAvatar(dark),
                                  )
                                : _buildPlaceholderAvatar(dark),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                /// Creator Info
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 20,
                        child: Text(
                          creator.fullName,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: dark ? AppColors.white : AppColors.dark,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (creator.userName.isNotEmpty)
                        SizedBox(
                          height: 18,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              '@${creator.userName}',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: AppColors.primaryColor),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      Obx(() {
                        final creatorStats = controller.getCreatorStats(
                          creator.id!,
                        );
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildStatChip(
                                icon: Iconsax.location,
                                value: creatorStats.places.toString(),
                                label: txt.places,
                                dark: dark,
                              ),
                              const SizedBox(width: 8),
                              _buildStatChip(
                                icon: Iconsax.document_text,
                                value: creatorStats.posts.toString(),
                                label: txt.posts,
                                dark: dark,
                              ),
                              const SizedBox(width: 8),
                              _buildStatChip(
                                icon: Iconsax.people,
                                value: creatorStats.followers.toString(),
                                label: txt.followers,
                                dark: dark,
                                onTap: isCurrentUser
                                    ? () => controller.showFollowersPopup(
                                        creator.id!,
                                        context,
                                      )
                                    : null,
                              ),
                              if (isCurrentUser) ...[
                                const SizedBox(width: 8),
                                _buildStatChip(
                                  icon: Iconsax.user_tick,
                                  value: creatorStats.following.toString(),
                                  label: txt.following,
                                  dark: dark,
                                  onTap: () => controller.showFollowingPopup(
                                    creator.id!,
                                    context,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),

            /// Top Badge
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.star, size: 10, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      // 'TOP',
                      txt.top,
                      // txt.top,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Creator Card Widget for Grid
  Widget _buildCreatorCard(
    BuildContext context,
    UserModel creator,
    bool dark,
    CreatorsController controller,
  ) {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    final isCurrentUser = creator.id == currentUserId;

    return ScaleButton(
      onPressed: () => _showCreatorDetails(context, creator, controller),
      child: Container(
        constraints: const BoxConstraints(
          maxHeight: 280, // Fixed maximum height
        ),
        decoration: BoxDecoration(
          color: dark ? AppColors.darkGrey : Colors.white,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.1 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            /// Avatar
            GestureDetector(
              onTap: () => _showAvatarDialog(context, creator),
              child: Stack(
                children: [
                  Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: dark ? AppColors.dark : AppColors.lightGrey,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppSizes.cardRadiusLg),
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 8,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: Hero(
                          tag: 'creator_avatar_${creator.id}',
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(35),
                            child: creator.profilePicture.isNotEmpty
                                ? CachedNetworkImage(
                                    imageUrl: creator.profilePicture,
                                    fit: BoxFit.cover,
                                    errorWidget: (context, url, error) =>
                                        _buildPlaceholderAvatar(dark),
                                  )
                                : _buildPlaceholderAvatar(dark),
                          ),
                        ),
                      ),
                    ),
                  ),

                  /// Top Creator Badge
                  if (creator.isTopCreator)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, size: 8, color: Colors.white),
                            SizedBox(width: 2),
                            Text(
                              'TOP',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),

            /// Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 18,
                          child: Text(
                            creator.fullName,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: dark
                                      ? AppColors.white
                                      : AppColors.dark,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (creator.userName.isNotEmpty)
                          SizedBox(
                            height: 17,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(
                                '@${creator.userName}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: AppColors.primaryColor,
                                      fontSize: 12,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Obx(() {
                      final creatorStats = controller.getCreatorStats(
                        creator.id!,
                      );
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStatItem(
                              icon: Iconsax.location,
                              value: creatorStats.places.toString(),
                              label: txt.places,
                              dark: dark,
                            ),
                            const SizedBox(width: 12),
                            _buildStatItem(
                              icon: Iconsax.document_text,
                              value: creatorStats.posts.toString(),
                              label: txt.posts,
                              dark: dark,
                            ),
                            const SizedBox(width: 12),
                            _buildStatItem(
                              icon: Iconsax.people,
                              value: creatorStats.followers.toString(),
                              label: txt.followers,
                              dark: dark,
                              onTap: isCurrentUser
                                  ? () => controller.showFollowersPopup(
                                      creator.id!,
                                      context,
                                    )
                                  : null,
                            ),
                            if (isCurrentUser) ...[
                              const SizedBox(width: 12),
                              _buildStatItem(
                                icon: Iconsax.user_tick,
                                value: creatorStats.following.toString(),
                                label: txt.following,
                                dark: dark,
                                onTap: () => controller.showFollowingPopup(
                                  creator.id!,
                                  context,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                    if (!isCurrentUser)
                      SizedBox(
                        height: 30,
                        child: Obx(() {
                          final isFollowing = controller.isFollowing(
                            creator.id!,
                          );
                          return ElevatedButton(
                            onPressed: () =>
                                controller.toggleFollow(creator.id!),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              backgroundColor: isFollowing
                                  ? Colors.transparent
                                  : AppColors.primaryColor,
                              foregroundColor: isFollowing
                                  ? AppColors.primaryColor
                                  : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSizes.cardRadiusMd,
                                ),
                                side: BorderSide(
                                  color: isFollowing
                                      ? AppColors.primaryColor
                                      : Colors.transparent,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  isFollowing
                                      ? Iconsax.tick_circle
                                      : Iconsax.add_circle,
                                  size: 14,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  // isFollowing ? 'Following' : 'Follow',
                                  isFollowing ? txt.unfollow : txt.follow,
                                  style: const TextStyle(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Avatar Placeholder
  Widget _buildPlaceholderAvatar(bool dark) {
    return Container(
      color: dark ? AppColors.dark : AppColors.lightGrey,
      child: Icon(
        Iconsax.user,
        size: 30,
        color: dark ? AppColors.lightGrey : AppColors.darkerGrey,
      ),
    );
  }

  /// Stat Chip for Top Creators
  Widget _buildStatChip({
    required IconData icon,
    required String value,
    required String label,
    required bool dark,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 80),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: dark
              ? Colors.black.withValues(alpha: 0.2)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 12,
              color: dark ? AppColors.lightGrey : AppColors.darkerGrey,
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: dark ? AppColors.white : AppColors.dark,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  /// Stat Item for Regular Grid
  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required bool dark,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 12,
                color: dark ? AppColors.lightGrey : AppColors.darkerGrey,
              ),
              const SizedBox(width: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: dark ? AppColors.white : AppColors.dark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: dark ? AppColors.lightGrey : AppColors.darkGrey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  /// Show Avatar Dialog
  void _showAvatarDialog(BuildContext context, UserModel creator) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryColor,
                            width: 3,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(75),
                          child: creator.profilePicture.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: creator.profilePicture,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) => Icon(
                                    Iconsax.user,
                                    size: 50,
                                    color: Colors.grey.shade400,
                                  ),
                                )
                              : Icon(
                                  Iconsax.user,
                                  size: 50,
                                  color: Colors.grey.shade400,
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        creator.fullName,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (creator.userName.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '@${creator.userName}',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: AppColors.primaryColor),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show Sort Options Bottom Sheet
  void _showSortOptions(BuildContext context, CreatorsController controller) {
    final dark = AppHelperFunctions.isDarkMode(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: dark ? AppColors.dark : AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.cardRadiusLg),
        ),
      ),
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                // 'Sort by',
                txt.sortBy,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: dark ? AppColors.white : AppColors.dark,
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              Expanded(
                child: ListView(
                  shrinkWrap: true,
                  children: CreatorSortOption.values.map((option) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        _getSortIcon(option),
                        color: controller.sortOption.value == option
                            ? AppColors.primaryColor
                            : (dark ? AppColors.lightGrey : AppColors.darkGrey),
                      ),
                      title: Text(
                        _getSortLabel(option),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: controller.sortOption.value == option
                              ? AppColors.primaryColor
                              : (dark ? AppColors.white : AppColors.dark),
                        ),
                      ),
                      trailing: controller.sortOption.value == option
                          ? Icon(
                              Iconsax.tick_circle,
                              color: AppColors.primaryColor,
                            )
                          : null,
                      onTap: () {
                        controller.setSortOption(option);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: AppSizes.lg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: Text(txt.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getSortIcon(CreatorSortOption option) {
    switch (option) {
      case CreatorSortOption.mostPlaces:
        return Iconsax.location;
      case CreatorSortOption.topRated:
        return Iconsax.star;
      case CreatorSortOption.mostFollowers:
        return Iconsax.people;
      case CreatorSortOption.newest:
        return Iconsax.calendar;
      case CreatorSortOption.name:
        return Iconsax.sort;
    }
  }

  String _getSortLabel(CreatorSortOption option) {
    switch (option) {
      case CreatorSortOption.mostPlaces:
        // return 'Most Places';
        return txt.mostPlaces;
      case CreatorSortOption.topRated:
        // return 'Top Rated';
        return txt.topRated;
      case CreatorSortOption.mostFollowers:
        // return 'Most Followers';
        return txt.mostFollowers;
      case CreatorSortOption.newest:
        // return 'Newest';
        return txt.newest;
      case CreatorSortOption.name:
        // return 'Name';
        return txt.name;
    }
  }

  /// Show Creator Details Screen
  void _showCreatorDetails(
    BuildContext context,
    UserModel creator,
    CreatorsController controller,
  ) {
    Get.to(
      () => CreatorDetailsScreen(creator: creator),
      transition: Transition.cupertino,
    );
  }
}
