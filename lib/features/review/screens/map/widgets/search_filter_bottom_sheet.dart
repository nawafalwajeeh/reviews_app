import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../controllers/place_map_controller.dart';

class SearchFilterBottomSheet extends StatelessWidget {
  const SearchFilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PlacesMapController.instance;
    final locale = AppLocalizations.of(context);
    final dark = AppHelperFunctions.isDarkMode(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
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
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace,
              vertical: AppSizes.md,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Iconsax.setting_4, color: AppColors.primaryColor),
                ),
                const SizedBox(width: AppSizes.spaceBtwItems),
                Text(
                  locale.searchFilters,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: dark ? AppColors.white : AppColors.black,
                  ),
                ),
                const Spacer(),
                Obx(
                  () => controller.searchFilters.value.hasActiveFilters
                      ? TextButton.icon(
                          onPressed: () => controller.clearAllFilters(),
                          icon: const Icon(Iconsax.refresh, size: 16),
                          label: Text(
                            locale.clearFilters,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.error,
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            color: dark
                                ? AppColors.darkGrey.withValues(alpha: 0.5)
                                : AppColors.grey.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () => Get.back(),
                            color: dark ? AppColors.white : AppColors.black,
                          ),
                        ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: dark ? AppColors.darkGrey : AppColors.grey),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              children: [
                // Quick Filters Section (Moved to top for better UX)
                _buildSectionHeader(
                  context,
                  locale.quickFilters,
                  Iconsax.flash_1,
                  dark,
                ),
                const SizedBox(height: AppSizes.md),
                _buildQuickFilters(context, controller, locale, dark),

                const SizedBox(height: AppSizes.spaceBtwSections),

                // Sort By Section
                _buildSectionHeader(context, locale.sortBy, Iconsax.sort, dark),
                const SizedBox(height: AppSizes.md),
                _buildSortOptions(context, controller, locale, dark),

                const SizedBox(height: AppSizes.spaceBtwSections),

                // Rating & Featured Section
                _buildSectionHeader(
                  context,
                  locale.filterPlaces,
                  Iconsax.filter,
                  dark,
                ), // Reusing existing text or generic
                const SizedBox(height: AppSizes.md),
                _buildRatingAndFeaturedOptions(
                  context,
                  controller,
                  locale,
                  dark,
                ),

                const SizedBox(height: AppSizes.spaceBtwSections),

                // Creator Filter Section
                _buildSectionHeader(
                  context,
                  locale.creators,
                  Iconsax.user_tag,
                  dark,
                ),
                const SizedBox(height: AppSizes.md),
                _buildCreatorFilterOptions(context, controller, locale, dark),

                const SizedBox(height: AppSizes.spaceBtwSections),

                const SizedBox(height: AppSizes.spaceBtwSections),

                // Location (Country/City) Section
                _buildSectionHeader(
                  context,
                  locale.mapLocation,
                  Iconsax.global,
                  dark,
                ),
                const SizedBox(height: AppSizes.md),
                _buildLocationFilterOptions(context, controller, locale, dark),

                const SizedBox(height: AppSizes.spaceBtwSections),

                // Distance Radius Section
                _buildSectionHeader(
                  context,
                  locale.distanceRadius,
                  Icons.radar,
                  dark,
                ),
                const SizedBox(height: AppSizes.md),
                _buildDistanceRadiusOptions(context, controller, locale, dark),

                const SizedBox(height: AppSizes.spaceBtwSections),

                // Area Filter Section
                _buildSectionHeader(
                  context,
                  locale.filterByArea,
                  Iconsax.map_1,
                  dark,
                ),
                const SizedBox(height: AppSizes.md),
                _buildAreaFilterOptions(context, controller, locale, dark),

                const SizedBox(height: AppSizes.lg),
              ],
            ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.all(AppSizes.defaultSpace),
            decoration: BoxDecoration(
              color: dark ? AppColors.dark : AppColors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Obx(
              () => ElevatedButton(
                onPressed: () {
                  controller.applyFilters();
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                  ),
                  elevation: 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Iconsax.tick_circle, color: AppColors.white),
                    const SizedBox(width: AppSizes.sm),
                    Text(
                      controller.searchFilters.value.hasActiveFilters
                          ? '${locale.applyFilters} (${controller.searchFilters.value.activeFilterCount})'
                          : locale.applyFilters,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
    bool dark,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primaryColor),
        const SizedBox(width: AppSizes.sm),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: dark ? AppColors.white : AppColors.dark,
          ),
        ),
      ],
    );
  }

  Widget _buildDistanceRadiusOptions(
    BuildContext context,
    PlacesMapController controller,
    AppLocalizations locale,
    bool dark,
  ) {
    final radiusOptions = [
      {'label': locale.within1km, 'value': 1000.0},
      {'label': locale.within5km, 'value': 5000.0},
      {'label': locale.within10km, 'value': 10000.0},
      {'label': locale.within25km, 'value': 25000.0},
      {'label': locale.within50km, 'value': 50000.0},
      {'label': locale.anyDistance, 'value': null},
    ];

    return Wrap(
      spacing: AppSizes.sm,
      runSpacing: AppSizes.sm,
      children: radiusOptions.map((option) {
        return Obx(() {
          final isSelected = option['value'] == null
              ? !controller.searchFilters.value.enableDistanceFilter
              : controller.searchFilters.value.radiusInMeters ==
                    option['value'];

          return FilterChip(
            label: Text(
              option['label'] as String,
              style: TextStyle(
                color: isSelected
                    ? AppColors.white
                    : (dark ? AppColors.lightGrey : AppColors.darkGrey),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            selected: isSelected,
            onSelected: (selected) {
              if (option['value'] == null) {
                controller.setDistanceRadius(null);
              } else {
                controller.setDistanceRadius(option['value'] as double);
              }
            },
            backgroundColor: dark
                ? AppColors.darkerGrey
                : AppColors.primaryColor.withValues(alpha: 0.05),
            selectedColor: AppColors.primaryColor,
            checkmarkColor: AppColors.white,
            side: BorderSide(
              color: isSelected
                  ? AppColors.primaryColor
                  : (dark ? AppColors.darkGrey : AppColors.grey),
            ),
          );
        });
      }).toList(),
    );
  }

  Widget _buildAreaFilterOptions(
    BuildContext context,
    PlacesMapController controller,
    AppLocalizations locale,
    bool dark,
  ) {
    return Column(
      children: [
        // Search in This Area button
        Obx(() {
          final isActive = controller.searchFilters.value.enableAreaFilter;
          return ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primaryColor
                    : AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
              ),
              child: Icon(
                Iconsax.scan,
                color: isActive ? AppColors.white : AppColors.primaryColor,
                size: 20,
              ),
            ),
            title: Text(
              locale.searchInThisArea,
              style: TextStyle(
                color: dark ? AppColors.lightGrey : AppColors.dark,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            trailing: Switch(
              value: isActive,
              onChanged: (value) => controller.toggleAreaFilter(),
              activeThumbColor: AppColors.primaryColor,
            ),
            contentPadding: EdgeInsets.zero,
          );
        }),
      ],
    );
  }

  Widget _buildQuickFilters(
    BuildContext context,
    PlacesMapController controller,
    AppLocalizations locale,
    bool dark,
  ) {
    final quickFilters = [
      {
        'label': locale.nearbyOnly,
        'icon': Iconsax.location,
        'getter': () => controller.searchFilters.value.nearbyOnly,
        'setter': () => controller.toggleNearbyFilter(),
      },
      {
        'label': locale.highestRated,
        'icon': Iconsax.star1,
        'getter': () => controller.searchFilters.value.highestRatedOnly,
        'setter': () => controller.toggleHighestRatedFilter(),
      },
      {
        'label': locale.mostPopular,
        'icon': Iconsax.heart,
        'getter': () => controller.searchFilters.value.mostPopularOnly,
        'setter': () => controller.toggleMostPopularFilter(),
      },
      {
        'label': locale.recentlyAdded,
        'icon': Iconsax.clock,
        'getter': () => controller.searchFilters.value.recentlyAddedOnly,
        'setter': () => controller.toggleRecentlyAddedFilter(),
      },
    ];

    return Wrap(
      spacing: AppSizes.sm,
      runSpacing: AppSizes.sm,
      children: quickFilters.map((filter) {
        return Obx(() {
          final isSelected = (filter['getter'] as Function)();
          return FilterChip(
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  filter['icon'] as IconData,
                  size: 16,
                  color: isSelected
                      ? AppColors.white
                      : (dark ? AppColors.lightGrey : AppColors.darkGrey),
                ),
                const SizedBox(width: 6),
                Text(
                  filter['label'] as String,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.white
                        : (dark ? AppColors.lightGrey : AppColors.darkGrey),
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
              ],
            ),
            selected: isSelected,
            onSelected: (selected) => (filter['setter'] as Function)(),
            backgroundColor: dark
                ? AppColors.darkerGrey
                : AppColors.primaryColor.withValues(alpha: 0.05),
            selectedColor: AppColors.primaryColor,
            checkmarkColor: AppColors.white,
            side: BorderSide(
              color: isSelected
                  ? AppColors.primaryColor
                  : (dark ? AppColors.darkGrey : AppColors.grey),
            ),
          );
        });
      }).toList(),
    );
  }

  Widget _buildSortOptions(
    BuildContext context,
    PlacesMapController controller,
    AppLocalizations locale,
    bool dark,
  ) {
    final sortOptions = [
      {'label': locale.relevance, 'value': 'relevance'},
      {'label': locale.highestRated, 'value': 'highest_rated'},
      {'label': locale.mostPopular, 'value': 'most_popular'},
      {'label': locale.newest, 'value': 'newest'},
    ];

    return Wrap(
      spacing: AppSizes.sm,
      runSpacing: AppSizes.sm,
      children: sortOptions.map((option) {
        return Obx(() {
          final isSelected =
              controller.searchFilters.value.sortBy == option['value'];
          return FilterChip(
            label: Text(
              option['label'] as String,
              style: TextStyle(
                color: isSelected
                    ? AppColors.white
                    : (dark ? AppColors.lightGrey : AppColors.darkGrey),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            selected: isSelected,
            onSelected: (selected) {
              if (selected) {
                controller.setSortBy(option['value'] as String);
              }
            },
            backgroundColor: dark
                ? AppColors.darkerGrey
                : AppColors.primaryColor.withValues(alpha: 0.05),
            selectedColor: AppColors.primaryColor,
            checkmarkColor: AppColors.white,
            side: BorderSide(
              color: isSelected
                  ? AppColors.primaryColor
                  : (dark ? AppColors.darkGrey : AppColors.grey),
            ),
          );
        });
      }).toList(),
    );
  }

  Widget _buildRatingAndFeaturedOptions(
    BuildContext context,
    PlacesMapController controller,
    AppLocalizations locale,
    bool dark,
  ) {
    return Column(
      children: [
        // Featured Only Switch
        Obx(() {
          final isFeatured = controller.searchFilters.value.featuredOnly;
          return SwitchListTile(
            title: Text(
              locale.featuredPlacesOnly,
              style: TextStyle(
                color: dark ? AppColors.lightGrey : AppColors.dark,
                fontWeight: FontWeight.w500,
              ),
            ),
            value: isFeatured,
            onChanged: (val) => controller.setFeaturedOnly(val),
            activeThumbColor: AppColors.white,
            activeTrackColor: AppColors.primaryColor,
          );
        }),

        const Divider(),

        // Min Rating Slider
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                locale.minimumRating,
                style: TextStyle(
                  color: dark ? AppColors.lightGrey : AppColors.dark,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Obx(() {
                final rating = controller.searchFilters.value.minRating;
                return Row(
                  children: [
                    Text(
                      // rating > 0 ? rating.toStringAsFixed(1) : 'Any',
                      rating > 0 ? rating.toStringAsFixed(1) : txt.any,
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: rating,
                        min: 0.0,
                        max: 5.0,
                        divisions: 10,
                        label: rating.toStringAsFixed(1),
                        activeColor: AppColors.primaryColor,
                        onChanged: (val) => controller.setMinRating(val),
                      ),
                    ),
                    const Icon(Iconsax.star1, color: Colors.amber, size: 20),
                  ],
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCreatorFilterOptions(
    BuildContext context,
    PlacesMapController controller,
    AppLocalizations locale,
    bool dark,
  ) {
    final creatorsController = Get.put(CreatorsController());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 90,
          child: Obx(() {
            final creators = creatorsController
                .allCreators; // Or allCreators if explicit search needed
            final selectedId = controller.searchFilters.value.selectedCreatorId;

            if (creators.isEmpty) {
              return Text(locale.noReviewsFound); // Fallback text
            }

            return ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: creators.length + 1, // +1 for "All" option
              separatorBuilder: (_, _) => const SizedBox(width: AppSizes.md),
              itemBuilder: (context, index) {
                if (index == 0) {
                  // "All" / Clear Option
                  final isSelected = selectedId == null || selectedId.isEmpty;
                  return GestureDetector(
                    onTap: () => controller.setSelectedCreator(null),
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryColor
                                  : Colors.transparent,
                              width: 2,
                            ),
                            color: dark
                                ? AppColors.darkerGrey
                                : AppColors.lightGrey,
                          ),
                          child: Icon(
                            Icons.clear_all,
                            color: dark ? AppColors.white : AppColors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          locale.all,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  );
                }

                final creator = creators[index - 1];
                final isSelected = selectedId == creator.id;

                // Badge for top creators (top 3 or those in topCreators list)
                final isTopMaker =
                    (index - 1) < 3 ||
                    creatorsController.topCreators.any(
                      (tc) => tc.id == creator.id,
                    );

                return GestureDetector(
                  onTap: () => controller.setSelectedCreator(
                    isSelected ? null : creator.id,
                  ),
                  child: Column(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2), // Border padding
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryColor
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 26,
                              backgroundImage: NetworkImage(
                                creator.profilePicture,
                              ),
                              backgroundColor: AppColors.grey,
                              onBackgroundImageError: (_, _) {},
                              child: creator.profilePicture.isEmpty
                                  ? const Icon(Icons.person)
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
                      const SizedBox(height: 4),
                      SizedBox(
                        width: 60,
                        child: Text(
                          creator.fullName,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: isSelected
                                    ? AppColors.primaryColor
                                    : null,
                                fontWeight: isSelected ? FontWeight.bold : null,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildLocationFilterOptions(
    BuildContext context,
    PlacesMapController controller,
    AppLocalizations locale,
    bool dark,
  ) {
    return Column(
      children: [
        // Country Selection
        Obx(() {
          final countries = [
            locale.anyCountry,
            ...controller.availableCountries,
          ];
          final selectedCountry =
              controller.searchFilters.value.selectedCountry ??
              locale.anyCountry;

          return _buildFilterDropdown(
            context,
            label: locale.country,
            value: selectedCountry,
            items: countries,
            onChanged: (val) {
              controller.setLocationFilter(
                country: val == locale.anyCountry ? null : val,
              );
            },
            dark: dark,
          );
        }),

        const SizedBox(height: AppSizes.md),

        // City Selection
        Obx(() {
          final cities = [locale.anyCity, ...controller.availableCities];
          final selectedCity =
              controller.searchFilters.value.selectedCity ?? locale.anyCity;

          return _buildFilterDropdown(
            context,
            label: locale.city,
            value: selectedCity,
            items: cities,
            onChanged: (val) {
              controller.setLocationFilter(
                country: controller.searchFilters.value.selectedCountry,
                city: val == locale.anyCity ? null : val,
              );
            },
            dark: dark,
          );
        }),
      ],
    );
  }

  Widget _buildFilterDropdown(
    BuildContext context, {
    required String label,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
    required bool dark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
      decoration: BoxDecoration(
        color: dark
            ? AppColors.darkerGrey
            : AppColors.lightGrey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        border: Border.all(color: dark ? AppColors.darkGrey : AppColors.grey),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          dropdownColor: dark ? AppColors.darkContainer : AppColors.white,
          style: TextStyle(
            color: dark ? AppColors.white : AppColors.black,
            fontSize: 14,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(value: item, child: Text(item));
          }).toList(),
          onChanged: onChanged,
          hint: Text('Select $label'),
        ),
      ),
    );
  }
}
