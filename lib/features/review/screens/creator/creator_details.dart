import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart'
    show AppHelperFunctions;

import '../../../../common/widgets/icons/circular_icon.dart';
import '../../../../common/widgets/place/place_card.dart';
import '../../../../common/widgets/texts/section_heading.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../../data/services/localization/localization_service.dart';
import '../../../../localization/app_localizations.dart';
import '../../../personalization/models/user_model.dart';
import '../../controllers/creators_controller.dart';
import '../../controllers/place_controller.dart';
import '../place/edit_place.dart';
import '../../../../common/widgets/post/post_card.dart';
import '../../../../data/repositories/post/post_repository.dart';
import '../../models/post_model.dart';
import 'widgets/follow_quick_access.dart';

/// Creator Details Screen
class CreatorDetailsScreen extends StatefulWidget {
  final UserModel creator;
  final String? heroTag;

  const CreatorDetailsScreen({super.key, required this.creator, this.heroTag});

  @override
  State<CreatorDetailsScreen> createState() => _CreatorDetailsScreenState();
}

class _CreatorDetailsScreenState extends State<CreatorDetailsScreen> {
  final CreatorsController controller = Get.find();
  final PlaceController placeController = Get.find();
  final ScrollController _scrollController = ScrollController();
  bool _showAppBarTitle = false;
  late Future<List<PostModel>> _userPostsFuture;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);
    controller.setViewingCreator(widget.creator);
    _userPostsFuture = Get.find<PostRepository>().fetchUserPosts(
      widget.creator.id!,
    );
  }

  void _scrollListener() {
    // if (_scrollController.hasClients && _scrollController.offset > 100) {
    if (_scrollController.hasClients && _scrollController.offset > 150) {
      if (!_showAppBarTitle) {
        setState(() {
          _showAppBarTitle = true;
        });
      }
    } else {
      if (_showAppBarTitle) {
        setState(() {
          _showAppBarTitle = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final currentUserId = AuthenticationRepository.instance.getUserID;
    final isCurrentUser = widget.creator.id == currentUserId;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        floatingActionButton: FollowQuickAccess(),
        body: NestedScrollView(
          controller: _scrollController,
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: SliverAppBar(
                  expandedHeight: 400, // Increase height for TabBar
                  floating: false,
                  pinned: true,
                  backgroundColor: dark ? AppColors.dark : Colors.white,
                  surfaceTintColor: Colors.transparent, // Disable surface tint
                  leading: IconButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    icon: AppCircularIcon(
                      icon: LocalizationService.instance.isRTL()
                          ? Iconsax.arrow_right
                          : Iconsax.arrow_left,
                      color: AppHelperFunctions.isDarkMode(context)
                          ? AppColors.white
                          : AppColors.dark,
                    ),
                  ),
                  title: _showAppBarTitle
                      ? Text(
                          widget.creator.fullName,
                          style: TextStyle(
                            color: dark ? Colors.white : Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null,
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: _buildProfileHeader(
                      context,
                      dark,
                      isCurrentUser,
                    ),
                  ),
                  bottom: PreferredSize(
                    preferredSize: const Size.fromHeight(50),
                    child: Container(
                      color: dark ? AppColors.dark : Colors.white,
                      child: TabBar(
                        labelColor: AppColors.primaryColor,
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: AppColors.primaryColor,
                        tabs: [
                          Tab(text: txt.places),
                          Tab(text: txt.posts), // Localization needed later
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              _CreatorPlacesTab(
                widget: widget,
                placeController: placeController,
                txt: txt,
                buildEmptyState: _buildEmptyState,
              ),
              _CreatorPostsTab(
                widget: widget,
                userPostsFuture: _userPostsFuture,
                buildEmptyState: _buildEmptyState,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Removed _buildPlacesList and _buildPostsList methods as they are now extracted to separate widgets below

  Widget _buildEmptyState(
    BuildContext context,
    bool dark,
    String text,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: dark ? AppColors.dark : AppColors.light,
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: dark ? AppColors.lightGrey : AppColors.darkGrey,
            ),
            const SizedBox(height: AppSizes.md),
            Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: dark ? AppColors.lightGrey : AppColors.darkGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Profile Header
  Widget _buildProfileHeader(
    BuildContext context,
    bool dark,
    bool isCurrentUser,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primaryColor.withValues(alpha: 0.9),
            AppColors.primaryColor.withValues(alpha: 0.6),
            dark ? AppColors.dark : Colors.white,
          ],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: 320,
            maxHeight: MediaQuery.of(context).size.height * 0.5,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.defaultSpace),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Avatar and Name
                  GestureDetector(
                    onTap: () => _showAvatarDialog(context, widget.creator),
                    child: Column(
                      children: [
                        Stack(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: Hero(
                                tag:
                                    widget.heroTag ??
                                    'creator_avatar_${widget.creator.id}',
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(60),
                                  child:
                                      widget.creator.profilePicture.isNotEmpty
                                      ? CachedNetworkImage(
                                          imageUrl:
                                              widget.creator.profilePicture,
                                          fit: BoxFit.cover,
                                          errorWidget: (context, url, error) =>
                                              _buildPlaceholderAvatar(true),
                                        )
                                      : _buildPlaceholderAvatar(true),
                                ),
                              ),
                            ),

                            Positioned(
                              left: 0,
                              bottom: 0,

                              child: // Follow Button
                              !isCurrentUser
                                  ? ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 40,
                                      ),
                                      child: Obx(() {
                                        final isFollowing = controller
                                            .isFollowing(widget.creator.id!);
                                        return GestureDetector(
                                          onTap: () => controller.toggleFollow(
                                            widget.creator.id!,
                                          ),
                                          child: Container(
                                            height: 50,
                                            width: 50,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: AppColors.white,
                                            ),
                                            child: Icon(
                                              isFollowing
                                                  ? Iconsax.user_tick
                                                  : Iconsax.user_add,
                                              size: 20,
                                              color: AppColors.primaryColor,
                                            ),
                                          ),
                                        );
                                      }),
                                    )
                                  : const SizedBox(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.creator.fullName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.creator.userName.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              // LocalizationService.instance.isRTL()
                              //     ? '${widget.creator.userName}@'
                              // :
                              '@${widget.creator.userName}',
                              // widget.creator.userName,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        if (widget.creator.bio.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              widget.creator.bio,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  // Stats Row
                  Obx(() {
                    final creatorStats = controller.getCreatorStats(
                      widget.creator.id!,
                    );
                    return Container(
                      constraints: const BoxConstraints(maxWidth: 400),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(
                          AppSizes.cardRadiusLg,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          Expanded(
                            child: _buildDetailStatItem(
                              count: creatorStats.places.toString(),
                              label: txt.places,
                            ),
                          ),
                          Expanded(
                            child: _buildDetailStatItem(
                              count: creatorStats.posts.toString(),
                              label: txt
                                  .posts, // Hardcoded for now as I don't know the exact localization key, but usually it matches
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => controller.showFollowersPopup(
                                widget.creator.id!,
                                context,
                              ),
                              child: _buildDetailStatItem(
                                count: creatorStats.followers.toString(),
                                label: txt.followers,
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => controller.showFollowingPopup(
                                widget.creator.id!,
                                context,
                              ),
                              child: _buildDetailStatItem(
                                count: creatorStats.following.toString(),
                                label: txt.following,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _buildDetailStatItem(
                              count: creatorStats.averageRating.toStringAsFixed(
                                1,
                              ),
                              label: txt.reviews,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderAvatar(bool dark) {
    return Container(
      color: dark ? AppColors.dark : AppColors.lightGrey,
      child: Icon(
        Iconsax.user,
        size: 40,
        color: dark ? AppColors.lightGrey : AppColors.darkerGrey,
      ),
    );
  }

  Widget _buildDetailStatItem({required String count, required String label}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: TextStyle(
            color: AppHelperFunctions.isDarkMode(context)
                ? Colors.white
                : AppColors.dark,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          // style: const TextStyle(color: Colors.white70, fontSize: 12),
          style: TextStyle(
            color: AppHelperFunctions.isDarkMode(context)
                ? Colors.white70
                : AppColors.dark,
            fontSize: 12,
          ),

          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Profile Content
  Widget _buildProfileContent(BuildContext context, bool dark) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSizes.defaultSpace),

          // Creator's Places
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSectionHeading(
                  // title: 'Creator Places',
                  title: txt.creatorPlaces,
                  showActionButton: false,
                ),
                const SizedBox(height: AppSizes.spaceBtwItems),

                // Places List
                Obx(() {
                  final creatorPlaces = placeController.places
                      .where((place) => place.userId == widget.creator.id)
                      .toList();

                  if (creatorPlaces.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(AppSizes.lg),
                      decoration: BoxDecoration(
                        color: dark ? AppColors.dark : AppColors.light,
                        borderRadius: BorderRadius.circular(
                          AppSizes.cardRadiusLg,
                        ),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Iconsax.location_slash,
                            size: 48,
                            color: dark
                                ? AppColors.lightGrey
                                : AppColors.darkGrey,
                          ),
                          const SizedBox(height: AppSizes.md),
                          Text(
                            // 'No places created yet',
                            txt.noPlacesCreatedYet,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: dark
                                      ? AppColors.lightGrey
                                      : AppColors.darkGrey,
                                ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: creatorPlaces.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSizes.spaceBtwItems),
                    itemBuilder: (_, index) {
                      final place = creatorPlaces[index];
                      // return PlaceCard(place: place);
                      bool isCreator =
                          (place.userId ==
                          AuthenticationRepository.instance.getUserID);

                      return PlaceCard(
                        place: place,
                        showEditOptions: isCreator,
                        onEdit: () {
                          if (isCreator) {
                            PlaceController.instance.initializeEditForm(place);
                            Get.to(() => EditPlaceScreen(place: place));
                          }
                        },
                        onDelete: () {
                          if (isCreator) {
                            PlaceController.instance
                                .deletePlaceWithConfirmation(place);
                          }
                        },
                      );
                    },
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.defaultSpace * 2),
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
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primaryColor,
                            width: 4,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(90),
                          child: creator.profilePicture.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: creator.profilePicture,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) => Icon(
                                    Iconsax.user,
                                    size: 60,
                                    color: Colors.grey.shade400,
                                  ),
                                )
                              : Icon(
                                  Iconsax.user,
                                  size: 60,
                                  color: Colors.grey.shade400,
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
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
                      if (creator.bio.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            creator.bio,
                            style: Theme.of(context).textTheme.bodyMedium,
                            textAlign: TextAlign.center,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        // 'Creator',
                        txt.creator,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey.shade600,
                        ),
                        textAlign: TextAlign.center,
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
}

/// Creator Card Shimmer
class CreatorCardShimmer extends StatelessWidget {
  const CreatorCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
}

class _CreatorPlacesTab extends StatefulWidget {
  const _CreatorPlacesTab({
    required this.widget,
    required this.placeController,
    required this.txt,
    required this.buildEmptyState,
  });

  final CreatorDetailsScreen widget;
  final PlaceController placeController;
  final AppLocalizations txt;
  final Widget Function(BuildContext, bool, String, IconData) buildEmptyState;

  @override
  State<_CreatorPlacesTab> createState() => _CreatorPlacesTabState();
}

class _CreatorPlacesTabState extends State<_CreatorPlacesTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dark = AppHelperFunctions.isDarkMode(context);

    return CustomScrollView(
      key: const PageStorageKey('places'),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          sliver: SliverToBoxAdapter(
            child: Obx(() {
              final creatorPlaces = widget.placeController.places
                  .where((place) => place.userId == widget.widget.creator.id)
                  .toList();

              if (creatorPlaces.isEmpty) {
                return widget.buildEmptyState(
                  context,
                  dark,
                  widget.txt.noPlacesCreatedYet,
                  Iconsax.location_slash,
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: creatorPlaces.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.spaceBtwItems),
                itemBuilder: (_, index) {
                  final place = creatorPlaces[index];
                  bool isCreator =
                      (place.userId ==
                      AuthenticationRepository.instance.getUserID);

                  return PlaceCard(
                    place: place,
                    showEditOptions: isCreator,
                    onEdit: () {
                      if (isCreator) {
                        PlaceController.instance.initializeEditForm(place);
                        Get.to(() => EditPlaceScreen(place: place));
                      }
                    },
                    onDelete: () {
                      if (isCreator) {
                        PlaceController.instance.deletePlaceWithConfirmation(
                          place,
                        );
                      }
                    },
                  );
                },
              );
            }),
          ),
        ),
      ],
    );
  }
}

class _CreatorPostsTab extends StatefulWidget {
  const _CreatorPostsTab({
    required this.widget,
    required this.userPostsFuture,
    required this.buildEmptyState,
  });

  final CreatorDetailsScreen widget;
  final Future<List<PostModel>> userPostsFuture;
  final Widget Function(BuildContext, bool, String, IconData) buildEmptyState;

  @override
  State<_CreatorPostsTab> createState() => _CreatorPostsTabState();
}

class _CreatorPostsTabState extends State<_CreatorPostsTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final dark = AppHelperFunctions.isDarkMode(context);

    return CustomScrollView(
      key: const PageStorageKey('posts'),
      slivers: [
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          sliver: FutureBuilder<List<PostModel>>(
            future: widget.userPostsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return SliverFillRemaining(
                  child: Center(
                    // child: Text('Error loading posts: ${snapshot.error}'),
                    child: Text('${txt.errorLoading} ${snapshot.error}'),
                  ),
                );
              }
              final posts = snapshot.data ?? [];
              if (posts.isEmpty) {
                return SliverFillRemaining(
                  child: widget.buildEmptyState(
                    context,
                    dark,
                    // 'No posts yet',
                    txt.noPostsYet,
                    Iconsax.gallery_slash,
                  ),
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppSizes.spaceBtwItems,
                    ),
                    child: PostCard(post: posts[index]),
                  );
                }, childCount: posts.length),
              );
            },
          ),
        ),
      ],
    );
  }
}
