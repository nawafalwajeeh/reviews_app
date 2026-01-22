import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/custom_search_bar.dart';
import 'package:reviews_app/features/review/models/category_extension.dart';
import '../../../../common/widgets/appbar/tabbar.dart';
import '../../../../common/widgets/headers/custom_header.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/enums.dart';
import '../../../../utils/constants/sizes.dart';
import '../../../../utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/popups/guest_interceptor.dart';
import '../../controllers/category_controller.dart';
import '../../controllers/place_controller.dart';
import '../../models/category_mapper.dart';
import '../categories/category_places.dart';
import '../gallery/gallery.dart';
import 'add_new_place.dart';
import 'widgets/filter_bottom_sheet.dart';
import 'widgets/place_list_tab.dart';
import '../../../../common/widgets/place/horizontal_place_card.dart';
import '../../../../common/widgets/shimmers/horizontal_place_shimmer.dart';
import '../../../../common/widgets/place/category/category_card.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import 'edit_place.dart';
import '../../models/place_model.dart'; // Added
import '../../models/category_model.dart'; // Added

class AllPlacesScreen extends StatelessWidget {
  const AllPlacesScreen({super.key});

  // Calculate the total height of the fixed header components
  static const double _kHeaderHeight = 70.0; // CustomHeader height
  static const double _kSearchHeight = 56.0; // AppSearchContainer height
  static const double _kTabBarHeight = 48.0; // CustomTabBar height
  // static const double _kTabBarHeight = 60.0; // CustomTabBar height
  static const double _kTotalExpandedHeight =
      _kHeaderHeight + _kSearchHeight + _kTabBarHeight;

  @override
  Widget build(BuildContext context) {
    final controller = CategoryController.instance;
    final placeController = PlaceController.instance;

    debugPrint('CategoryModels:  ${controller.categoryModels}');

    return DefaultTabController(
      length: controller.categoryModels.length,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            if (AuthenticationRepository.instance.isGuestUser) {
              AppGuestInterceptor.showSignInPrompt();
            } else {
              Get.to(() => const AddNewPlaceScreen());
            }
          },
          backgroundColor: AppColors.primaryColor,
          child: const Icon(Icons.add, color: AppColors.white),
        ),

        // 1. Replace the Column with NestedScrollView
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            // Calculate category counts for the tab bar
            final Map<String, int> categoryCounts = {};
            for (final place in placeController.places) {
              categoryCounts[place.categoryId] =
                  (categoryCounts[place.categoryId] ?? 0) + 1;
            }

            return [
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: SliverAppBar(
                  automaticallyImplyLeading: false,
                  expandedHeight: _kTotalExpandedHeight,
                  floating: true,
                  pinned: true,
                  snap: false,
                  forceElevated: innerBoxIsScrolled,
                  backgroundColor: AppHelperFunctions.isDarkMode(context)
                      ? AppColors.black
                      : AppColors.white,
                  surfaceTintColor: Colors.transparent,
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: Column(
                      children: [
                        CustomHeader(
                          title: AppLocalizations.of(context).discoverPlaces,
                          icon: Iconsax.image,
                          onPressed: () => Get.to(() => ImageGalleryScreen()),
                        ),
                        CustomSearchFieldWithUserAvatar(),
                        const SizedBox(height: AppSizes.spaceBtwItems / 2),
                      ],
                    ),
                  ),
                  bottom: CustomTabBar(
                    tabs: controller.categoryModels.map((category) {
                      final count = categoryCounts[category.id] ?? 0;
                      return Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              category.getLocalizedName(context),
                              style: TextStyle(
                                color: AppHelperFunctions.isDarkMode(context)
                                    ? AppColors.white
                                    : AppColors.dark,
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Obx(() {
                            // final count =
                            //     controller.categoryCounts[category.id] ?? 0;
                            // final count = categoryCounts[category.id] ?? 0;
                            // if (count == 0) return const SizedBox.shrink();
                            if (count > 0)
                              // return Container(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppHelperFunctions.isDarkMode(context)
                                      ? AppColors.white.withValues(alpha: 0.2)
                                      : AppColors.dark,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  count.toString(),
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.apply(
                                        color: AppColors.white,
                                        fontSizeFactor: 0.8,
                                      ),
                                ),
                              ),
                            // );
                            // }),
                          ],
                        ),
                      );
                    }).toList(),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Builder(
                          builder: (innerContext) {
                            return Obx(() {
                              final layout =
                                  PlaceController.instance.layoutType.value;
                              IconData icon;
                              switch (layout) {
                                case PlaceLayoutType.grid:
                                  icon = Iconsax.grid_1;
                                  break;
                                case PlaceLayoutType.horizontal:
                                  icon = Iconsax.row_horizontal;
                                  break;
                                case PlaceLayoutType.categoryFeeds:
                                  icon = Iconsax.element_4;
                                  break;
                                case PlaceLayoutType.list:
                                  icon = Iconsax.row_vertical;
                              }
                              return IconButton(
                                onPressed: () =>
                                    PlaceController.instance.toggleLayout(),
                                icon: Icon(
                                  icon,
                                  color: AppHelperFunctions.isDarkMode(context)
                                      ? AppColors.white
                                      : AppColors.primaryColor,
                                  size: 20,
                                ),
                              );
                            });
                          },
                        ),
                        Builder(
                          builder: (innerContext) {
                            return IconButton(
                              onPressed: () => showModalBottomSheet(
                                context: innerContext,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (_) => const FilterBottomSheet(),
                              ),
                              icon: Icon(
                                Iconsax.setting_4,
                                color: AppHelperFunctions.isDarkMode(context)
                                    ? AppColors.white
                                    : AppColors.primaryColor,
                                size: 20,
                              ),
                            );
                          },
                        ),
                        Builder(
                          builder: (innerContext) {
                            final dark = AppHelperFunctions.isDarkMode(
                              innerContext,
                            );
                            return GestureDetector(
                              onTap: () =>
                                  _showCategoryFilter(innerContext, controller),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSizes.md,
                                  vertical: AppSizes.sm,
                                ),
                                margin: const EdgeInsets.only(
                                  right: AppSizes.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: dark
                                      ? AppColors.dark.withValues(alpha: 0.5)
                                      : AppColors.light,
                                  borderRadius: BorderRadius.circular(
                                    AppSizes.cardRadiusLg,
                                  ),
                                  border: Border.all(
                                    color: AppColors.primaryColor.withValues(
                                      alpha: 0.2,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Iconsax.filter_edit,
                                      color:
                                          AppHelperFunctions.isDarkMode(context)
                                          ? AppColors.white
                                          : AppColors.primaryColor,
                                      size: 20,
                                    ),
                                    const SizedBox(width: AppSizes.xs),
                                    Text(
                                      AppLocalizations.of(
                                        context,
                                      ).selectCategory,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color:
                                                AppHelperFunctions.isDarkMode(
                                                  context,
                                                )
                                                ? AppColors.white
                                                : AppColors.primaryColor,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ];
          },

          // TabBarView becomes the body and scrolls independently
          body: Obx(() {
            if (PlaceController.instance.layoutType.value ==
                PlaceLayoutType.categoryFeeds) {
              return _buildCategoryFeeds(context, controller);
            }
            return TabBarView(
              children: controller.categoryModels.map((categoryModel) {
                return PlaceListTab(
                  categoryId: categoryModel.id,
                  // futureMethod: controller.getCategoryPlaces(
                  //   categoryId: categoryModel.id,
                  //   limit: -1,
                  // ),
                );
              }).toList(),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildCategoryFeeds(
    BuildContext context,
    CategoryController controller,
  ) {
    try {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          ),
          _buildSliverList(controller),
        ],
      );
    } catch (e) {
      return CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.only(
              // top: _kTotalExpandedHeight + 50,
              top: _kTotalExpandedHeight - 110,
            ), // إزاحة يدوية
            sliver: _buildSliverList(controller),
          ),
        ],
      );
    }
  }

  SliverList _buildSliverList(CategoryController controller) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final category = controller.categoryModels[index];
        // final category = controller.categoryModels[index + 1];
        final dark = AppHelperFunctions.isDarkMode(context);

        // DEBUG: For each category being built
        debugPrint('Building category index $index: ${category.name}');

        // Calculate count for this category from places list
        final currentCount = PlaceController.instance.places
            .where((place) => place.categoryId == category.id)
            .length;

        // DEBUG: Force check for category 1 (index 0)
        if (index == 0) {
          debugPrint('=== CATEGORY 1 DETAILS ===');
          debugPrint('ID: ${category.id}');
          debugPrint('Name: ${category.name}');
          debugPrint('Icon Key: ${category.iconKey}');
          debugPrint('Gradient Key: ${category.gradientKey}');
          debugPrint('Icon Color: ${category.iconColorValue}');
          debugPrint('Places Count: $currentCount');

          // Test CategoryMapper
          try {
            final icon = CategoryMapper.getIcon(category.iconKey);
            debugPrint('CategoryMapper Icon: $icon');
          } catch (e) {
            debugPrint('CategoryMapper Icon ERROR: $e');
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Row(
                children: [
                  CategoryCard(
                    height: 40,
                    width: 40,
                    titleSize: 0,
                    title: '',
                    categoryId: category.id,
                    icon: CategoryMapper.getIcon(category.iconKey),
                    gradientColors: CategoryMapper.getGradientColors(
                      category.gradientKey,
                    ),
                    iconColor: CategoryMapper.getIconColor(
                      category.iconColorValue,
                    ),
                    // placeCount: currentCount,
                    onTap: () {
                      Get.to(() => CategoryPlacesScreen(category: category));
                    },
                  ),
                  Expanded(
                    child: Text(
                      category.getLocalizedName(context),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(width: AppSizes.sm),
                  // Obx(() {
                  // final currentCount = PlaceController.instance.places
                  //     .where((place) => place.categoryId == category.id)
                  //     .length;
                  // final dark = AppHelperFunctions.isDarkMode(context);

                  // return Row(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (currentCount > 0)
                        Container(
                          margin: const EdgeInsets.only(right: AppSizes.xs),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: dark
                                ? AppColors.white.withValues(alpha: 0.15)
                                : AppColors.dark.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            currentCount.toString(),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: dark
                                      ? AppColors.white
                                      : AppColors.dark,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                    ],
                  ),
                  // );
                  // }),
                ],
              ),
            ),

            // Place Stream
            SizedBox(
              height: 180,
              child: _HorizontalCategoryList(category: category),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
          ],
        );
      }, childCount: controller.categoryModels.length),
    );
  }

  // Helper to bridge stream
  Stream<List<PlaceModel>> createStreamForCategory(String id) {
    return PlaceController.instance.placeRepository.streamPlacesForCategory(
      categoryId: id,
    );
  }

  // 0c173ed9-cab5-40fc-9e76-808be36a45f1

  void _showCategoryFilter(
    BuildContext context,
    CategoryController controller,
  ) {
    // Get PlaceController instance to calculate counts
    final placeController = PlaceController.instance;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final dark = AppHelperFunctions.isDarkMode(context);
        final searchQuery = ''.obs;

        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          decoration: BoxDecoration(
            color: dark ? AppColors.dark : AppColors.white,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppSizes.cardRadiusLg),
              topRight: Radius.circular(AppSizes.cardRadiusLg),
            ),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(AppSizes.defaultSpace),
                child: Row(
                  children: [
                    Icon(Iconsax.filter, color: AppColors.primaryColor),
                    const SizedBox(width: AppSizes.sm),
                    Text(
                      AppLocalizations.of(context).selectCategory,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: dark ? AppColors.white : AppColors.black,
                          ),
                    ),
                    const Spacer(),
                    Container(
                      decoration: BoxDecoration(
                        color: dark
                            ? AppColors.darkGrey.withValues(alpha: 0.5)
                            : AppColors.grey.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(sheetContext),
                        color: dark ? AppColors.white : AppColors.black,
                      ),
                    ),
                  ],
                ),
              ),

              // Search Field
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.defaultSpace,
                  0,
                  AppSizes.defaultSpace,
                  AppSizes.defaultSpace,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                  decoration: BoxDecoration(
                    color: dark
                        ? AppColors.darkGrey.withValues(alpha: 0.3)
                        : AppColors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(50), // Pill shape
                    border: Border.all(
                      color: dark ? AppColors.darkGrey : AppColors.grey,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Iconsax.search_normal,
                        size: 16, // Smaller icon
                        color: dark ? AppColors.lightGrey : AppColors.darkGrey,
                      ),
                      const SizedBox(width: AppSizes.sm),
                      Expanded(
                        child: TextField(
                          onChanged: (value) => searchQuery.value = value,
                          decoration: InputDecoration(
                            // hintText: 'Search Category...',
                            hintText: txt.search,
                            hintStyle: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: dark
                                      ? AppColors.lightGrey
                                      : AppColors.darkGrey,
                                  fontSize: 13, // Smaller font
                                ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 12, // Compact vertical padding
                            ),
                          ),
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Divider(
                height: 1,
                color: dark ? AppColors.darkGrey : AppColors.grey,
              ),

              // List
              Expanded(
                child: Obx(() {
                  // Calculate counts
                  // We use a Map to store counts for O(1) access inside the list builder
                  final categoryCounts = <String, int>{};
                  for (final place in placeController.places) {
                    categoryCounts[place.categoryId] =
                        (categoryCounts[place.categoryId] ?? 0) + 1;
                  }

                  // Filter categories based on search query
                  final query = searchQuery.value.toLowerCase();
                  final allCategories = controller.categoryModels;
                  final filteredCategories = allCategories
                      .where(
                        (cat) => cat
                            .getLocalizedName(context)
                            .toLowerCase()
                            .contains(query),
                      )
                      .toList();

                  return ListView.builder(
                    padding: const EdgeInsets.all(AppSizes.defaultSpace),
                    itemCount: filteredCategories.length,
                    itemBuilder: (_, index) {
                      final category = filteredCategories[index];
                      // Find original index for tab controller
                      final originalIndex = allCategories.indexOf(category);

                      // Use the context from AllPlacesScreen to access DefaultTabController
                      final currentIndex = DefaultTabController.of(
                        context,
                      ).index;
                      final isSelected = currentIndex == originalIndex;
                      final count = categoryCounts[category.id] ?? 0;

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSizes.spaceBtwItems,
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primaryColor
                                  : AppColors.primaryColor.withValues(
                                      alpha: 0.1,
                                    ),
                              borderRadius: BorderRadius.circular(
                                AppSizes.cardRadiusMd,
                              ),
                            ),
                            child: Icon(
                              CategoryMapper.getIcon(category.iconKey),
                              color: isSelected
                                  ? AppColors.white
                                  : AppColors.primaryColor,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            category.getLocalizedName(context),
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                  color: isSelected
                                      ? AppColors.primaryColor
                                      : (dark
                                            ? AppColors.lightGrey
                                            : AppColors.darkGrey),
                                ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                count.toString(),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: dark
                                          ? AppColors.lightGrey
                                          : AppColors.darkGrey,
                                    ),
                              ),
                              const SizedBox(width: AppSizes.sm),
                              if (isSelected)
                                const Icon(
                                  Iconsax.tick_circle,
                                  color: AppColors.primaryColor,
                                  size: 20,
                                ),
                            ],
                          ),
                          contentPadding: EdgeInsets.zero,
                          onTap: () {
                            // Jump to tab
                            DefaultTabController.of(
                              context,
                            ).animateTo(originalIndex);
                            Navigator.pop(sheetContext);
                          },
                        ),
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
}

class _HorizontalCategoryList extends StatefulWidget {
  final CategoryModel category;
  const _HorizontalCategoryList({required this.category});

  @override
  State<_HorizontalCategoryList> createState() =>
      _HorizontalCategoryListState();
}

class _HorizontalCategoryListState extends State<_HorizontalCategoryList> {
  late Stream<List<PlaceModel>> _placesStream;

  @override
  void initState() {
    super.initState();
    // Use the repo stream directly or controller wrapper
    _placesStream = PlaceController.instance.placeRepository
        .streamPlacesForCategory(categoryId: widget.category.id);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PlaceModel>>(
      stream: _placesStream,
      builder: (context, snapshot) {
        const loader = AppHorizontalPlaceShimmer();

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(left: AppSizes.defaultSpace),
            child: loader,
          );
        }

        if (snapshot.hasError) {
          return Center(child: Text('${txt.error}: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          // Return empty or valid container to maintain layout
          return Center(
            // child: Text(AppLocalizations.of(context).noReviewsFound),
            child: Text(AppLocalizations.of(context).noPlacesFound),
          );
        }

        final places = snapshot.data!;
        final currentUserId = AuthenticationRepository.instance.getUserID;

        return ListView.separated(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.defaultSpace,
          ),
          scrollDirection: Axis.horizontal,
          itemCount: places.length,
          separatorBuilder: (_, __) =>
              const SizedBox(width: AppSizes.spaceBtwItems),
          itemBuilder: (context, index) {
            final place = places[index];
            final isCreator = place.userId == currentUserId;

            return HorizontalPlaceCard(
              place: place,
              heroTag: 'places_screen_horiz_${place.id}',
              showEditOptions: isCreator,
              onEdit: () {
                if (isCreator) {
                  Get.to(() => EditPlaceScreen(place: place));
                }
              },
              onDelete: () => isCreator
                  ? PlaceController.instance.deletePlaceWithConfirmation(place)
                  : () {},
            );
          },
        );
      },
    );
  }
}
