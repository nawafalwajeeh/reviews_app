import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/place/place_card.dart';
import 'package:reviews_app/common/widgets/shimmers/big_card_shimmer.dart';
import 'package:reviews_app/common/widgets/texts/section_heading.dart';
import 'package:reviews_app/common/widgets/post/post_card.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart'
    show PlaceController;
import 'package:reviews_app/features/review/controllers/search_controller.dart';
import 'package:reviews_app/features/review/models/category_extension.dart';
import 'package:reviews_app/features/review/models/category_model.dart';
import 'package:reviews_app/features/review/models/place_model.dart';
import 'package:reviews_app/features/review/screens/categories/all_categories.dart';
import 'package:reviews_app/features/review/controllers/category_controller.dart';
import 'package:reviews_app/common/widgets/place/small_place_card.dart';
import 'package:reviews_app/common/widgets/post/small_post_card.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';

import '../../../../common/widgets/place/category/category_card.dart';
import '../../models/category_mapper.dart';

class SearchScreen extends StatelessWidget {
  SearchScreen({super.key});

  final searchController = Get.put(AppSearchController());
  final TextEditingController _textEditingController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);
    // Sync text controller with search query
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_textEditingController.text != searchController.searchQuery.value) {
        _textEditingController.text = searchController.searchQuery.value;
      }
    });

    return Scaffold(
      appBar: CustomAppBar(
        title: Text(
          txt.searchPlaces,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          /// Layout Toggle Button
          Obx(() {
            final layout = searchController.layoutType.value;
            IconData icon;
            switch (layout) {
              case PlaceLayoutType.grid:
                icon = Iconsax.grid_1;
                break;
              // case PlaceLayoutType.horizontal:
              //   icon = Iconsax.row_horizontal;
              //   break;
              case PlaceLayoutType.list:
              default:
                icon = Iconsax.row_vertical;
            }
            return IconButton(
              onPressed: () => searchController.toggleLayout(),
              icon: Icon(
                icon,
                color: AppHelperFunctions.isDarkMode(context)
                    ? AppColors.white
                    : AppColors.primaryColor,
                size: 24,
              ),
              tooltip: txt.changeLayout,
            );
          }),
          TextButton(
            onPressed: () {
              searchController.clearSearch();
              Get.back();
            },
            child: Text(
              txt.cancel,
              style: TextStyle(
                color: AppHelperFunctions.isDarkMode(context)
                    ? AppColors.white
                    : AppColors.primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.defaultSpace,
                  ),
                  child: Column(
                    children: [
                      /// Enhanced Search Bar
                      _buildEnhancedSearchBar(context, txt),

                      /// Result Tabs - Only show when there are results or searching
                      Obx(() => _buildResultTabs(context, txt)),
                    ],
                  ),
                ),

                /// Search Content
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSizes.defaultSpace),
                      child: Obx(
                        () => AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          child: _buildSearchContent(context, txt),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          /// Premium Voice Search Overlay
          Obx(
            () => searchController.isListening.value
                ? _VoiceOverlay(controller: searchController)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedSearchBar(BuildContext context, AppLocalizations txt) {
    return Column(
      children: [
        /// Language Toggle Button
        Obx(
          () => Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Chip(
                label: Text(
                  searchController.currentLanguageName,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: AppColors.white),
                ),
                backgroundColor: AppColors.primaryColor,
              ),
              IconButton(
                icon: Icon(
                  Icons.translate,
                  color: AppHelperFunctions.isDarkMode(context)
                      ? AppColors.white
                      : AppColors.primaryColor,
                ),
                onPressed: searchController.toggleLanguage,
                tooltip: searchController.currentLanguage.value == 'en-US'
                    ? txt.switchToArabic
                    : txt.switchToEnglish,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.sm),

        /// Search Field with Real-time Voice & Clear Button
        Row(
          children: [
            // User Avatar (Beside search bar)
            if (Get.isRegistered<UserController>())
              Obx(() {
                final user = UserController.instance.user.value;
                return GestureDetector(
                  onTap: () => Get.toNamed('/profile'),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        width: 1.5,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryColor,
                      backgroundImage: user.profilePicture.isNotEmpty
                          ? CachedNetworkImageProvider(user.profilePicture)
                          : null,
                      child: user.profilePicture.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 20,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  ),
                );
              }),
            const SizedBox(width: 8),

            /// Search Field
            Expanded(
              child: Obx(() {
                // Sync controller with search query
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  final currentText = _textEditingController.text;
                  final searchText = searchController.searchQuery.value;

                  // Update if different
                  if (currentText != searchText) {
                    _textEditingController.text = searchText;
                  }
                });

                return TextFormField(
                  autofocus: true,
                  controller: _textEditingController,
                  onChanged: (query) {
                    // Update controller
                    searchController.searchQuery.value = query;

                    // If user starts typing different text while in category mode
                    if (searchController.isCategorySearch.value &&
                        query != searchController.selectedCategoryName.value) {
                      searchController.isCategorySearch.value = false;
                      searchController.selectedCategoryId.value = '';
                      searchController.selectedCategoryName.value = '';
                    }

                    if (query.isNotEmpty) {
                      searchController.onSearchQueryChanged(query);
                    } else {
                      searchController.clearAllResults();
                    }
                  },
                  onFieldSubmitted: (query) {
                    if (query.isNotEmpty) {
                      searchController.smartSearch(
                        query: query,
                        searchType: SearchType.everything,
                        searchMode: SearchMode.text,
                      );
                      FocusScope.of(context).unfocus();
                    }
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Iconsax.search_normal),
                    hintText: txt.searchPlacesCategories,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: AppSizes.md - 4,
                    ),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        /// ✅ CLEAR BUTTON - Shows when there's text OR category is selected
                        if (searchController.searchQuery.value.isNotEmpty ||
                            searchController
                                .selectedCategoryId
                                .value
                                .isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              color: AppHelperFunctions.isDarkMode(context)
                                  ? AppColors.white
                                  : AppColors.primaryColor,
                              size: 20,
                            ),
                            onPressed: () {
                              // FIXED: Clear everything properly
                              searchController.clearSearch();
                              _textEditingController.clear();
                              FocusScope.of(context).unfocus();
                            },
                            tooltip: txt.clearSearch,
                          ),

                        /// Voice Search Button
                        Obx(() {
                          if (searchController.isListening.value) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppHelperFunctions.isDarkMode(context)
                                        ? AppColors.white
                                        : AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            );
                          }
                          return IconButton(
                            icon: Icon(
                              Icons.mic,
                              color: AppHelperFunctions.isDarkMode(context)
                                  ? AppColors.white
                                  : AppColors.primaryColor,
                              size: 20,
                            ),
                            onPressed: () {
                              searchController.searchQuery.value = '';
                              _textEditingController.clear();
                              searchController.startListening();
                            },
                            tooltip:
                                '${txt.voiceSearch} (${searchController.currentLanguageName})',
                          );
                        }),
                      ],
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(width: AppSizes.spaceBtwItems),

            /// Filter Button
            OutlinedButton(
              onPressed: () => _showFilterBottomSheet(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.grey),
                padding: const EdgeInsets.all(12),
              ),
              child: const Icon(Iconsax.filter, size: 20),
            ),
          ],
        ),

        /// Real-time Speech Recognition Text
        Obx(() {
          if (searchController.recognizedText.value.isNotEmpty &&
              searchController.isListening.value) {
            return Padding(
              padding: const EdgeInsets.only(top: AppSizes.sm),
              child: Column(
                children: [
                  Text(
                    txt.listening,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '"${searchController.recognizedText.value}"',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primaryColor,
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          return const SizedBox();
        }),
      ],
    );
  }

  Widget _buildResultTabs(BuildContext context, AppLocalizations txt) {
    if (!searchController.hasSearched.value &&
        searchController.searchQuery.value.isEmpty &&
        !searchController.isCategorySearch.value) {
      return const SizedBox.shrink();
    }

    final tabs = [
      {'label': txt.all, 'icon': Iconsax.category, 'id': 0},
      {'label': txt.places, 'icon': Iconsax.location, 'id': 1},
      {'label': txt.categories, 'icon': Iconsax.menu_1, 'id': 2},
      {'label': txt.creators, 'icon': Iconsax.user_octagon, 'id': 3},
      {'label': txt.posts, 'icon': Iconsax.document_text, 'id': 4},
    ];

    return Container(
      height: 45,
      margin: const EdgeInsets.only(top: AppSizes.md),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: tabs.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSizes.sm),
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final isSelected = searchController.selectedTab.value == tab['id'];

          return GestureDetector(
            onTap: () => searchController.selectedTab.value = tab['id'] as int,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryColor : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? AppColors.primaryColor : AppColors.grey,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                children: [
                  Icon(
                    tab['icon'] as IconData,
                    size: 16,
                    color: isSelected ? Colors.white : AppColors.darkerGrey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    tab['label'] as String,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: isSelected ? Colors.white : AppColors.darkerGrey,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchContent(BuildContext context, AppLocalizations txt) {
    // Show real-time searching (Hybrid Shimmer)
    if (searchController.isRealTimeSearching.value) {
      return _buildHybridShimmer(context);
    }

    // Show loading for full searches
    if (searchController.isLoading.value) {
      return const PlaceCardShimmer();
    }

    final hasSearchQuery = searchController.searchQuery.value.isNotEmpty;
    final hasResults = searchController.hasResults;
    final isCategorySearch = searchController.isCategorySearch.value;

    if ((hasSearchQuery || isCategorySearch) && !hasResults) {
      return _buildNoResultsState(context, txt);
    }

    if ((hasSearchQuery || isCategorySearch) && hasResults) {
      return _buildSearchResults(context, txt);
    }

    return _buildInitialState(context, txt);
  }

  Widget _buildHybridShimmer(BuildContext context) {
    return Column(
      children: const [
        PlaceCardShimmer(),
        SizedBox(height: AppSizes.spaceBtwSections),
        PlaceCardShimmer(),
      ],
    );
  }

  Widget _buildInitialState(BuildContext context, AppLocalizations txt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// 1. Recent Searches (Top Priority)
        _buildRecentSearches(context, txt),

        const SizedBox(height: AppSizes.spaceBtwSections),

        /// 3. Popular Categories (Search Suggestions - Chips)
        _buildSearchSuggestions(context),

        const SizedBox(height: AppSizes.spaceBtwSections),

        /// 4. Popular Creators (Horizontal List with Badges)
        _buildTopCreators(context, txt),
        const SizedBox(height: AppSizes.spaceBtwSections),

        /// 2. Trending Places (Vertical List)
        FutureBuilder<List<PlaceModel>>(
          future: searchController.getTrendingPlaces(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const PlaceCardShimmer();
            }

            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              return _buildTrendingPlaces(snapshot.data!, context, txt);
            }

            return const SizedBox();
          },
        ),

        // const SizedBox(height: AppSizes.spaceBtwSections),

        // /// 3. Popular Categories (Search Suggestions - Chips)
        // _buildSearchSuggestions(context),
        const SizedBox(height: AppSizes.spaceBtwSections),

        // /// 4. Popular Creators (Horizontal List with Badges)
        // _buildTopCreators(context, txt),
        // const SizedBox(height: AppSizes.spaceBtwSections),

        /// 5. Browse Categories (The "Explore All" Card at Bottom)
        _buildBrowseCategories(context, txt),
      ],
    );
  }

  Widget _buildRecentSearches(BuildContext context, AppLocalizations txt) {
    return Obx(() {
      if (searchController.searchHistory.isEmpty) return const SizedBox();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppSectionHeading(
                title: txt.searchHistory,
                showActionButton: false,
              ),
              TextButton(
                onPressed: () => searchController.searchHistory.clear(),
                child: Text(
                  txt.clear,
                  style: const TextStyle(color: AppColors.primaryColor),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.sm),
          Wrap(
            spacing: AppSizes.sm,
            runSpacing: AppSizes.xs,
            children: searchController.searchHistory.take(5).map((query) {
              return ActionChip(
                label: Text(
                  query,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                onPressed: () {
                  _textEditingController.text = query;
                  searchController.smartSearch(query: query);
                },
                backgroundColor: AppHelperFunctions.isDarkMode(context)
                    ? AppColors.darkerGrey
                    : AppColors.grey.withValues(alpha: 0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                side: BorderSide.none,
                avatar: const Icon(
                  Icons.history,
                  size: 14,
                  color: AppColors.primaryColor,
                ),
              );
            }).toList(),
          ),
        ],
      );
    });
  }

  Widget _buildTrendingPlaces(
    List<PlaceModel> places,
    BuildContext context,
    AppLocalizations txt,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(title: txt.trendingPlaces, showActionButton: false),
        const SizedBox(height: AppSizes.spaceBtwItems),
        AnimationLimiter(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: places.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSizes.spaceBtwItems),
            itemBuilder: (context, index) {
              final place = places[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSizes.sm),
                        child: Image.network(
                          place.thumbnail,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            width: 50,
                            height: 50,
                            color: AppColors.grey,
                            child: const Icon(Icons.place),
                          ),
                        ),
                      ),
                      title: Text(
                        place.title,
                        style: Theme.of(context).textTheme.bodyLarge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Iconsax.eye, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                PlaceController.instance.formatViewCount(
                                  place.viewCount,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSizes.sm),
                          Text(
                            place.address.shortAddress,
                            style: Theme.of(context).textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      trailing: Chip(
                        label: Text('${place.averageRating}'),
                        backgroundColor: AppColors.primaryColor.withOpacity(
                          0.2,
                        ),
                      ),
                      onTap: () =>
                          Get.to(() => PlaceDetailsScreen(place: place)),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchSuggestions(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(
          title: locale.browseCategories,
          showActionButton: false,
        ),

        const SizedBox(height: AppSizes.spaceBtwItems),

        Obx(() {
          final categories = searchController.getVisibleCategories();

          final hasMore = searchController.hasMoreCategories;
          final totalCategories = searchController
              .getSearchSuggestions()
              .length;
          final isShowingAll =
              searchController.visibleCategoriesCount.value >= totalCategories;

          if (categories.isEmpty) {
            return Text(locale.noCategoriesAvailable);
          }

          return Column(
            children: [
              AnimationLimiter(
                child: Wrap(
                  spacing: AppSizes.sm,
                  runSpacing: AppSizes.sm,
                  children: List.generate(categories.length, (index) {
                    final englishCategoryName = categories[index];
                    // Get localized display name but keep English for search
                    final category = CategoryController.instance.allCategories
                        .firstWhere(
                          (cat) => cat.name == englishCategoryName,
                          orElse: () => CategoryModel.empty(),
                        );

                    final displayName = category.id.isNotEmpty
                        ? category.getLocalizedName(context)
                        : englishCategoryName;

                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: ScaleAnimation(
                        child: FadeInAnimation(
                          child: GestureDetector(
                            onTap: () {
                              searchController.searchByCategoryName(
                                displayName,
                                context,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.md,
                                vertical: AppSizes.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppHelperFunctions.isDarkMode(context)
                                    ? AppColors.darkerGrey
                                    : AppColors.grey,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.primaryColor.withValues(
                                    alpha: 0.3,
                                  ),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.category,
                                    size: 16,
                                    color: AppColors.primaryColor,
                                  ),
                                  const SizedBox(width: AppSizes.xs),
                                  Text(
                                    displayName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium
                                        ?.copyWith(
                                          color:
                                              AppHelperFunctions.isDarkMode(
                                                context,
                                              )
                                              ? AppColors.white
                                              : AppColors.dark,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              if (totalCategories > 10) ...[
                const SizedBox(height: AppSizes.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (hasMore && !isShowingAll)
                      ElevatedButton.icon(
                        onPressed: searchController.loadMoreCategories,
                        icon: Icon(
                          Icons.expand_more,
                          size: 16,
                          color: AppHelperFunctions.isDarkMode(context)
                              ? AppColors.white
                              : AppColors.primaryColor,
                        ),
                        label: Text(
                          '${locale.showMore} (${totalCategories - categories.length} ${locale.left})',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          foregroundColor:
                              AppHelperFunctions.isDarkMode(context)
                              ? AppColors.white
                              : AppColors.primaryColor,
                        ),
                      )
                    else if (isShowingAll)
                      ElevatedButton.icon(
                        onPressed: searchController.resetCategories,
                        icon: const Icon(Icons.expand_less, size: 16),
                        label: Text(locale.viewLess),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          foregroundColor:
                              AppHelperFunctions.isDarkMode(context)
                              ? AppColors.white
                              : AppColors.primaryColor,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          );
        }),
      ],
    );
  }

  Widget _buildSearchResults(BuildContext context, AppLocalizations txt) {
    return Obx(() {
      final tabId = searchController.selectedTab.value;
      final isCategorySearch = searchController.isCategorySearch.value;
      final categoryName = searchController.selectedCategoryName.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Results Header
          if (isCategorySearch && categoryName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.md),
              child: Text(
                '${txt.foundPlacesIn(searchController.placeResults.length)} "$categoryName"',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

          /// 1. Categories (Tab 0 or 2)
          if ((tabId == 0 || tabId == 2) &&
              searchController.categoryResults.isNotEmpty &&
              !isCategorySearch) ...[
            _buildCategoryResults(context, txt),
            const SizedBox(height: AppSizes.spaceBtwSections),
          ],

          /// 2. Creators (Tab 0 or 3)
          if ((tabId == 0 || tabId == 3) &&
              searchController.creatorResults.isNotEmpty &&
              !isCategorySearch) ...[
            _buildCreatorResults(context, txt),
            const SizedBox(height: AppSizes.spaceBtwSections),
          ],

          /// 3. Places (Tab 0 or 1)
          if ((tabId == 0 || tabId == 1) &&
              searchController.placeResults.isNotEmpty) ...[
            if (tabId == 0 &&
                (searchController.categoryResults.isNotEmpty ||
                    searchController.creatorResults.isNotEmpty))
              AppSectionHeading(title: txt.places, showActionButton: false),
            const SizedBox(height: AppSizes.spaceBtwItems),
            _buildPlaceResults(),
            const SizedBox(height: AppSizes.spaceBtwSections),
          ],

          /// 4. Posts (Tab 0 or 4)
          if ((tabId == 0 || tabId == 4) &&
              searchController.postResults.isNotEmpty &&
              !isCategorySearch) ...[
            _buildPostResults(context, txt),
          ],

          /// No Results for specific tab
          if (_isCurrentTabEmpty(tabId)) _buildNoResultsState(context, txt),
        ],
      );
    });
  }

  bool _isCurrentTabEmpty(int tabId) {
    switch (tabId) {
      case 1:
        return searchController.placeResults.isEmpty;
      case 2:
        return searchController.categoryResults.isEmpty;
      case 3:
        return searchController.creatorResults.isEmpty;
      case 4:
        return searchController.postResults.isEmpty;
      default:
        return !searchController.hasResults;
    }
  }

  Widget _buildCategoryResults(BuildContext context, AppLocalizations txt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(
          title: AppLocalizations.of(context).categories,
          showActionButton: false,
        ),
        const SizedBox(height: AppSizes.spaceBtwItems),
        Obx(() {
          final layout = searchController.layoutType.value;
          final categories = searchController.categoryResults;

          if (layout == PlaceLayoutType.grid) {
            return AnimationLimiter(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSizes.md,
                  crossAxisSpacing: AppSizes.md,
                  childAspectRatio: 0.8,
                ),
                itemBuilder: (context, index) {
                  final CategoryModel category = categories[index];
                  return AnimationConfiguration.staggeredGrid(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    columnCount: 3,
                    child: ScaleAnimation(
                      child: FadeInAnimation(
                        child: CategoryCard(
                          title: category.getLocalizedName(context),
                          categoryId: category.id,
                          icon: CategoryMapper.getIcon(category.iconKey),
                          gradientColors: CategoryMapper.getGradientColors(
                            category.gradientKey,
                          ),
                          iconColor: CategoryMapper.getIconColor(
                            category.iconColorValue,
                          ),
                          onTap: () => _onCategoryTap(context, category),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          } else if (layout == PlaceLayoutType.horizontal) {
            return SizedBox(
              height: 100,
              child: AnimationLimiter(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSizes.md),
                  itemBuilder: (context, index) {
                    final CategoryModel category = categories[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        horizontalOffset: 50.0,
                        child: FadeInAnimation(
                          child: CategoryCard(
                            title: category.getLocalizedName(context),
                            categoryId: category.id,
                            icon: CategoryMapper.getIcon(category.iconKey),
                            gradientColors: CategoryMapper.getGradientColors(
                              category.gradientKey,
                            ),
                            iconColor: CategoryMapper.getIconColor(
                              category.iconColorValue,
                            ),
                            onTap: () => _onCategoryTap(context, category),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          } else {
            // List View (Default)
            return AnimationLimiter(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: categories.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.md),
                itemBuilder: (context, index) {
                  final CategoryModel category = categories[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: ListTile(
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(AppSizes.sm),
                              color: AppColors.primaryColor.withValues(
                                alpha: 0.1,
                              ),
                            ),
                            child: Icon(
                              CategoryMapper.getIcon(category.iconKey),
                              color: AppColors.primaryColor,
                              size: 20,
                            ),
                          ),
                          title: Text(category.getLocalizedName(context)),
                          trailing: const Icon(Iconsax.arrow_right_3, size: 16),
                          onTap: () => _onCategoryTap(context, category),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }
        }),
      ],
    );
  }

  void _onCategoryTap(BuildContext context, CategoryModel category) {
    // FIXED: Set category name in search field
    final categoryName = category.getLocalizedName(context);
    _textEditingController.text = categoryName;

    // Use post-frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchController.searchByCategory(
        categoryId: category.id,
        categoryName: categoryName,
        context: context,
      );
    });
  }

  Widget _buildPlaceResults() {
    return Obx(() {
      final layout = searchController.layoutType.value;
      final places = searchController.placeResults;

      if (layout == PlaceLayoutType.grid) {
        return AnimationLimiter(
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: places.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              // crossAxisCount: 2,
              // mainAxisSpacing: AppSizes.md,
              // crossAxisSpacing: AppSizes.md,
              // childAspectRatio: 0.75,
              crossAxisCount: 2,
              mainAxisExtent: 260,
              mainAxisSpacing: AppSizes.gridViewSpacing,
              crossAxisSpacing: AppSizes.gridViewSpacing,
            ),
            itemBuilder: (context, index) =>
                AnimationConfiguration.staggeredGrid(
                  columnCount: 2,
                  position: index,
                  duration: const Duration(milliseconds: 375),
                  child: ScaleAnimation(
                    child: FadeInAnimation(
                      child: SmallPlaceCard(
                        place: places[index],
                        heroTag: 'search_place_grid_${places[index].id}',
                      ),
                    ),
                  ),
                ),
          ),
        );
      } else {
        // List View
        return AnimationLimiter(
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: places.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSizes.spaceBtwSections),
            itemBuilder: (context, index) {
              final place = places[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 375),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: PlaceCard(
                      place: place,
                      showEditOptions: false,
                      heroTag: 'search_place_list_${place.id}',
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }
    });
  }

  Widget _buildTopCreators(BuildContext context, AppLocalizations txt) {
    final controller = Get.put(CreatorsController());
    final locale = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(title: locale.creators, showActionButton: false),
        const SizedBox(height: AppSizes.spaceBtwItems),
        SizedBox(
          height: 100,
          child: Obx(() {
            if (controller.allCreators.isEmpty) {
              return const SizedBox();
            }
            return AnimationLimiter(
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: controller.allCreators.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSizes.spaceBtwItems),
                itemBuilder: (_, index) {
                  final creator = controller.allCreators[index];
                  // Badge for top creators (e.g., top 3 or those in topCreators list)
                  final isTopMaker =
                      index < 3 ||
                      controller.topCreators.any((tc) => tc.id == creator.id);

                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      horizontalOffset: 50.0,
                      child: FadeInAnimation(
                        child: GestureDetector(
                          onTap: () => Get.to(
                            () => CreatorDetailsScreen(creator: creator),
                          ),
                          child: Column(
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  CircleAvatar(
                                    radius: 30,
                                    backgroundImage: NetworkImage(
                                      creator.profilePicture,
                                    ),
                                    backgroundColor: AppColors.grey,
                                    onBackgroundImageError: (_, __) {},
                                    child: creator.profilePicture.isEmpty
                                        ? const Icon(Icons.person)
                                        : null,
                                  ),
                                  if (isTopMaker)
                                    Positioned(
                                      top: -2,
                                      right: -2,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.amber,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.star,
                                          size: 10,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              SizedBox(
                                width: 70,
                                child: Text(
                                  creator.fullName,
                                  style: Theme.of(context).textTheme.labelSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildCreatorResults(BuildContext context, AppLocalizations txt) {
    final locale = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(title: locale.creators, showActionButton: false),
        const SizedBox(height: AppSizes.spaceBtwItems),
        Obx(() {
          final layout = searchController.layoutType.value;
          final creators = searchController.creatorResults;

          if (layout == PlaceLayoutType.grid) {
            return AnimationLimiter(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: creators.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: AppSizes.md,
                  crossAxisSpacing: AppSizes.md,
                  childAspectRatio: 0.7,
                ),
                itemBuilder: (context, index) {
                  final creator = creators[index];
                  return AnimationConfiguration.staggeredGrid(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    columnCount: 3,
                    child: ScaleAnimation(
                      child: FadeInAnimation(
                        child: _buildCreatorItem(context, creator),
                      ),
                    ),
                  );
                },
              ),
            );
          } else if (layout == PlaceLayoutType.list) {
            return AnimationLimiter(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: creators.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.md),
                itemBuilder: (context, index) {
                  final creator = creators[index];
                  return AnimationConfiguration.staggeredList(
                    position: index,
                    duration: const Duration(milliseconds: 375),
                    child: SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(
                        child: ListTile(
                          leading: CircleAvatar(
                            radius: 25,
                            backgroundImage: NetworkImage(
                              creator.profilePicture,
                            ),
                            backgroundColor: AppColors.grey,
                            onBackgroundImageError: (_, __) {},
                            child: creator.profilePicture.isEmpty
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          title: Text(creator.fullName),
                          subtitle: Text(
                            '@${creator.userName}',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          trailing: const Icon(Iconsax.arrow_right_3, size: 16),
                          onTap: () => Get.to(
                            () => CreatorDetailsScreen(creator: creator),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          } else {
            // Horizontal View (Default)
            return SizedBox(
              height: 140,
              child: AnimationLimiter(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: creators.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(width: AppSizes.md),
                  itemBuilder: (context, index) {
                    final creator = creators[index];
                    return AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        horizontalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildCreatorItem(context, creator),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          }
        }),
      ],
    );
  }

  Widget _buildCreatorItem(BuildContext context, creator) {
    return GestureDetector(
      onTap: () => Get.to(() => CreatorDetailsScreen(creator: creator)),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(AppSizes.sm),
        decoration: BoxDecoration(
          color: AppHelperFunctions.isDarkMode(context)
              ? AppColors.darkerGrey.withValues(alpha: 0.5)
              : AppColors.grey.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(AppSizes.md),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: NetworkImage(creator.profilePicture),
              backgroundColor: AppColors.grey,
              onBackgroundImageError: (_, __) {},
              child: creator.profilePicture.isEmpty
                  ? const Icon(Icons.person)
                  : null,
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              creator.fullName,
              style: Theme.of(context).textTheme.labelLarge,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
            Text(
              '@${creator.userName}',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppColors.primaryColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrowseCategories(BuildContext context, AppLocalizations txt) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(
          title: txt.allCategories,
          showActionButton: true,
          buttonTitle: txt.viewAll,
          onPressed: () => Get.to(() => AllCategoriesScreen()),
        ),
        const SizedBox(height: AppSizes.spaceBtwItems),
        AnimationLimiter(
          child: AnimationConfiguration.staggeredGrid(
            columnCount: 2,
            position: 0,
            duration: const Duration(milliseconds: 375),
            child: FadeInAnimation(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.lg),
                decoration: BoxDecoration(
                  color: AppHelperFunctions.isDarkMode(context)
                      ? AppColors.dark
                      : AppColors.light,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                  border: Border.all(
                    color: AppHelperFunctions.isDarkMode(context)
                        ? AppColors.darkerGrey
                        : AppColors.grey,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Iconsax.discover_1,
                      size: 40,
                      color: AppColors.primaryColor,
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Text(
                      txt.exploreAllCategories,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSizes.md),
                    SizedBox(
                      width: 250,
                      child: ElevatedButton(
                        onPressed: () => Get.to(() => AllCategoriesScreen()),
                        child: Text(txt.viewAllCategories),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNoResultsState(BuildContext context, AppLocalizations txt) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spaceBtwSections),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: AppColors.grey),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Text(
              AppLocalizations.of(context).noDataFound,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Text(
              AppLocalizations.of(context).tryDifferentKeywords,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            ElevatedButton(
              onPressed: () => searchController.clearSearch(),
              child: Text(AppLocalizations.of(context).clearSearch),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostResults(BuildContext context, AppLocalizations txt) {
    final tabId = searchController.selectedTab.value;
    final posts = searchController.postResults;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeading(
          title: AppLocalizations.of(context).posts,
          showActionButton: false,
        ),
        const SizedBox(height: AppSizes.spaceBtwItems),
        Obx(() {
          final layout = searchController.layoutType.value;

          if (layout == PlaceLayoutType.grid) {
            return AnimationLimiter(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSizes.md,
                  crossAxisSpacing: AppSizes.md,
                  childAspectRatio: 0.8,
                ),
                itemCount: posts.length,
                itemBuilder: (context, index) =>
                    AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      columnCount: 2,
                      child: ScaleAnimation(
                        child: FadeInAnimation(
                          child: SmallPostCard(
                            post: posts[index],
                            heroTag: 'search_post_grid_${posts[index].id}',
                          ),
                        ),
                      ),
                    ),
              ),
            );
          } else if (layout == PlaceLayoutType.horizontal) {
            // Can use HorizontalPostCard if it exists, otherwise SmallPostCard in a list
            return AnimationLimiter(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: posts.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.md),
                itemBuilder: (context, index) =>
                    AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: SmallPostCard(
                            post: posts[index],
                            heroTag: 'search_post_horiz_${posts[index].id}',
                          ),
                        ),
                      ),
                    ),
              ),
            );
          } else {
            // List view (Fixed overflow by using ListView instead of GridView)
            return AnimationLimiter(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: tabId == 4 ? posts.length : posts.take(5).length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.md),
                itemBuilder: (context, index) =>
                    AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: PostCard(
                            post: posts[index],
                            heroTag: 'search_post_list_${posts[index].id}',
                          ),
                        ),
                      ),
                    ),
              ),
            );
          }
        }),
      ],
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: AppSizes.defaultSpace,
          right: AppSizes.defaultSpace,
          top: AppSizes.defaultSpace,
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  AppSectionHeading(
                    title: AppLocalizations.of(context).filterPlaces,
                    showActionButton: false,
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Iconsax.close_square),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              Text(
                AppLocalizations.of(context).sortBy,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems / 2),
              _buildSortingDropdown(context),
              const SizedBox(height: AppSizes.spaceBtwSections),

              Text(
                AppLocalizations.of(context).minimumRating,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              Obx(
                () => Column(
                  children: [
                    Slider(
                      value: searchController.minRating.value,
                      min: 0,
                      max: 5,
                      divisions: 5,
                      label: searchController.minRating.value.toStringAsFixed(
                        1,
                      ),
                      onChanged: (value) {
                        searchController.minRating.value = value;
                      },
                    ),
                    Text(
                      '${searchController.minRating.value.toStringAsFixed(1)} ${txt.starsAndAbove}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              Obx(
                () => CheckboxListTile(
                  title: Text(txt.featuredPlacesOnly),
                  value: searchController.showFeaturedOnly.value,
                  onChanged: (value) {
                    searchController.showFeaturedOnly.value = value ?? false;
                  },
                ),
              ),

              const SizedBox(height: AppSizes.spaceBtwSections),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    searchController.applyFiltersAndSearch();
                    Get.back();
                  },
                  child: Text(AppLocalizations.of(context).applyFilters),
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortingDropdown(BuildContext context) {
    final locale = AppLocalizations.of(context);

    return Obx(
      () => DropdownButtonFormField<String>(
        initialValue: searchController.selectedSortingOption.value,
        onChanged: (String? newValue) {
          if (newValue != null) {
            searchController.selectedSortingOption.value = newValue;
          }
        },
        items: searchController.sortingOptions.map((String value) {
          String displayText = value;
          switch (value) {
            case 'Relevance':
              displayText = locale.relevance;
              break;
            case 'Highest Rated':
              displayText = locale.highestRated;
              break;
            case 'Most Reviewed':
              displayText = locale.mostReviewed;
              break;
            case 'Most Liked':
              displayText = locale.mostLiked;
              break;
            case 'Newest':
              displayText = locale.newest;
              break;
            case 'Name (A-Z)':
              displayText = locale.nameAZ;
              break;
            case 'Name (Z-A)':
              displayText = locale.nameZA;
              break;
            case 'Distance':
              displayText = locale.distance;
              break;
            case 'Price':
              displayText = locale.price;
              break;
            case 'Rating':
              displayText = locale.rating;
              break;
            case 'Featured':
              displayText = locale.featured;
              break;
          }

          return DropdownMenuItem<String>(
            value: value,
            child: Text(displayText),
          );
        }).toList(),
        decoration: const InputDecoration(
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: AppSizes.md),
        ),
      ),
    );
  }
}

/// ========== PREMIUM VOICE OVERLAY ==========
class _VoiceOverlay extends StatefulWidget {
  final AppSearchController controller;
  const _VoiceOverlay({required this.controller});

  @override
  State<_VoiceOverlay> createState() => _VoiceOverlayState();
}

class _VoiceOverlayState extends State<_VoiceOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    return Material(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                AnimatedBuilder(
                  animation: _pulseAnimation,
                  builder: (context, child) {
                    return Container(
                      width: 150 * _pulseAnimation.value,
                      height: 150 * _pulseAnimation.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryColor.withValues(alpha: 0.2),
                      ),
                    );
                  },
                ),
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryColor,
                  ),
                  child: const Icon(Icons.mic, color: Colors.white, size: 50),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            Text(
              locale.listening,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: AppSizes.md),
            Obx(
              () => Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
                child: Text(
                  widget.controller.recognizedText.value.isEmpty
                      ? locale.speakNow
                      : '"${widget.controller.recognizedText.value}"',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontStyle: FontStyle.italic,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections * 2),
            IconButton(
              onPressed: () => widget.controller.isListening.value = false,
              icon: const Icon(Icons.close, color: Colors.white, size: 40),
            ),
          ],
        ),
      ),
    );
  }
}
