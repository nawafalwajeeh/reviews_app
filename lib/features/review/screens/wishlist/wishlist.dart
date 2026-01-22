import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/tabbar.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/custom_search_bar.dart';
import 'package:reviews_app/common/widgets/headers/custom_header.dart';
import 'package:reviews_app/common/widgets/layouts/grid_layout.dart';
import 'package:reviews_app/common/widgets/place/small_place_card.dart';
import 'package:reviews_app/common/widgets/shimmers/vertical_place_shimmer.dart';
import 'package:reviews_app/features/review/controllers/favourite_controller.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import '../../../../common/widgets/loaders/animation_loader.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../navigation_menu.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../../../utils/helpers/cloud_helper_functions.dart';
import '../../../../utils/helpers/helper_functions.dart';
import '../gallery/gallery.dart';

// Imports for Posts
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/common/widgets/post/post_card.dart';

class FavouriteScreen extends StatelessWidget {
  const FavouriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(FavouritesController());
    final postController =
        PostController.instance; // Helper to access post controller
    final dark = AppHelperFunctions.isDarkMode(context);

    return Scaffold(
      body: DefaultTabController(
        length: 2,
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.sm),
          child: Column(
            children: [
              const SizedBox(height: AppSizes.spaceBtwItems),

              // Header
              Obx(
                () => CustomHeader(
                  title: AppLocalizations.of(context).favorites,
                  icon: Iconsax.image,
                  isFavorite: true,
                  favoriteCount: controller.favorites.length,
                  onPressed: () => Get.to(() => ImageGalleryScreen()),
                ),
              ),

              const SizedBox(height: AppSizes.spaceBtwItems),

              // Search
              CustomSearchFieldWithUserAvatar(),
              const SizedBox(height: AppSizes.spaceBtwItems),

              // Tab Bar
              Container(
                height: 50,
                decoration: BoxDecoration(
                  // color: dark ? Colors.grey.shade900 : Colors.grey.shade200,
                  color: dark ? Colors.grey.shade900 : AppColors.darkGrey,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: CustomTabBar(
                  tabs: [
                    Tab(text: txt.places),
                    Tab(text: txt.posts),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),

              // Tab Views
              Expanded(
                child: TabBarView(
                  children: [
                    // Places Tab
                    _buildPlacesTab(controller, context),

                    // Posts Tab
                    _buildPostsTab(postController, context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlacesTab(
    FavouritesController controller,
    BuildContext context,
  ) {
    return Obx(
      () => FutureBuilder(
        future: controller.favoritePlaces(),
        builder: (context, snapshot) {
          const loader = AppVerticalPlaceShimmer(itemCount: 4);
          final emptyWidget = AppAnimationLoaderWidget(
            text: AppLocalizations.of(context).wishlistEmpty,
            animation: AppImages.pencilAnimation,
            showAction: true,
            // actionText: AppLocalizations.of(context).letsAddSome,
            actionText: txt.letsAddSome,
            onActionPressed: () {
              Get.off(
                () => const NavigationMenu(),
                arguments: NavigationController.instance.selectedIndex.value =
                    0,
              );
            },
          );
          final widget = AppCloudHelperFunctions.checkMultiRecordState(
            snapshot: snapshot,
            loader: loader,
            nothingFound: emptyWidget,
          );
          if (widget != null) return widget;

          final places = snapshot.data!;
          return ListView(
            shrinkWrap: true,
            physics: const BouncingScrollPhysics(),
            children: [
              // AppGridLayout(
              //   itemCount: places.length,
              //   crossAxisCount: 2,
              //   mainAxisExtent: 260,
              //   childAspectRatio: 1.0,
              //   itemBuilder: (_, index) => SmallPlaceCard(place: places[index]),
              // ),
              AppGridLayout(
                itemCount: places.length,
                crossAxisCount: 2,
                mainAxisExtent: 260,
                childAspectRatio: 1.0,
                itemBuilder: (_, index) => SmallPlaceCard(place: places[index]),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPostsTab(PostController controller, BuildContext context) {
    return Obx(
      () => StreamBuilder<List<PostModel>>(
        stream: controller.getSavedPostsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            // return Center(child: Text('Error: ${snapshot.error}'));
            return Center(child: Text('${txt.error}: ${snapshot.error}'));
          }

          final posts = snapshot.data ?? [];

          if (posts.isEmpty) {
            // return AppAnimationLoaderWidget(
            //   // text: 'No saved posts yet',
            //   text: 'No saved posts yet',
            //   animation: AppImages.pencilAnimation,
            //   showAction: true,
            //   actionText: 'Explore Posts',
            //   onActionPressed: () {
            //     // Navigate to Posts Feed (Home or specific tab)
            //     NavigationController.instance.selectedIndex.value =
            //         0; // Assuming home is 0
            //     Get.off(() => const NavigationMenu());
            //   },
            // );
            return AppAnimationLoaderWidget(
              text: txt.noSavedPostsYet,
              animation: AppImages.pencilAnimation,
              showAction: true,
              actionText: txt.explorePosts,
              onActionPressed: () {
                NavigationController.instance.selectedIndex.value = 0;
                Get.off(() => const NavigationMenu());
              },
            );
          }

          return ListView.separated(
            itemCount: posts.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppSizes.spaceBtwItems),
            itemBuilder: (context, index) {
              final post = posts[index];
              return PostCard(post: post);
            },
          );
        },
      ),
    );
  }
}
