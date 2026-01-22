import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/enums.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/features/review/screens/place/widgets/creator_filter_widget.dart';

class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  // Country names mapping for Arabic localization
  static const Map<String, String> countryNamesAr = {
    'Saudi Arabia': 'المملكة العربية السعودية',
    'United Arab Emirates': 'الإمارات العربية المتحدة',
    'Kuwait': 'الكويت',
    'Qatar': 'قطر',
    'Oman': 'عمان',
    'Bahrain': 'البحرين',
    'Egypt': 'مصر',
    'Jordan': 'الأردن',
    'Lebanon': 'لبنان',
    'Yemen': 'اليمن',
    'Iraq': 'العراق',
    'Syria': 'سوريا',
    'Palestine': 'فلسطين',
    'Morocco': 'المغرب',
    'Algeria': 'الجزائر',
    'Tunisia': 'تونس',
    'Libya': 'ليبيا',
    'Sudan': 'السودان',
    'United States': 'الولايات المتحدة',
    'United Kingdom': 'المملكة المتحدة',
  };

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PlaceController>();
    final dark = AppHelperFunctions.isDarkMode(context);
    final isArabic = Get.locale?.languageCode == 'ar';

    return Container(
      padding: const EdgeInsets.all(AppSizes.defaultSpace),
      decoration: BoxDecoration(
        color: dark ? AppColors.dark : AppColors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(AppSizes.cardRadiusLg),
          topRight: Radius.circular(AppSizes.cardRadiusLg),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  txt.filters,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Sort By
            Text(txt.sortBy, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Obx(
              () => Wrap(
                spacing: 8,
                children: PlaceSortOption.values.map((option) {
                  final isSelected = controller.sortOption.value == option;
                  return ChoiceChip(
                    label: Text(_getSortOptionText(option)),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) controller.sortOption.value = option;
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Rating
            Text(txt.minRating, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Obx(
              () => Row(
                children: List.generate(5, (index) {
                  final rating = index + 1;
                  return IconButton(
                    onPressed: () => controller.minRating.value = rating,
                    icon: Icon(
                      controller.minRating.value >= rating
                          ? Iconsax.star5
                          : Iconsax.star,
                      color: AppColors.primaryColor,
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Near Me Filter
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  isArabic ? 'بالقرب مني' : 'Near Me',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Obx(
                  () => Switch(
                    value: controller.useLocationFilter.value,
                    onChanged: (value) =>
                        controller.useLocationFilter.value = value,
                    activeThumbColor: AppColors.primaryColor,
                  ),
                ),
              ],
            ),
            Obx(() {
              if (controller.useLocationFilter.value) {
                return Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Iconsax.location, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          '${isArabic ? 'المسافة:' : 'Distance:'} ${controller.searchRadius.value.round()} KM',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ],
                    ),
                    Slider(
                      value: controller.searchRadius.value,
                      min: 1,
                      max: 100,
                      divisions: 99,
                      label: '${controller.searchRadius.value.round()} KM',
                      onChanged: (value) =>
                          controller.searchRadius.value = value,
                      activeColor: AppColors.primaryColor,
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),
            const SizedBox(height: AppSizes.spaceBtwSections),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Media
            Text(txt.addPhotos, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Obx(
              () => Column(
                children: [
                  CheckboxListTile(
                    title: Text(txt.onlyWithPhotos),
                    value: controller.onlyWithPhotos.value,
                    onChanged: (value) =>
                        controller.onlyWithPhotos.value = value ?? false,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  CheckboxListTile(
                    title: Text(txt.onlyWithVideos),
                    value: controller.onlyWithVideos.value,
                    onChanged: (value) =>
                        controller.onlyWithVideos.value = value ?? false,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            // Country Filter
            Text(
              AppLocalizations.of(context).country,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Obx(() {
              // Get unique countries from all places
              final countries = controller.places
                  .map((p) => p.address.country)
                  .where((c) => c.isNotEmpty)
                  .toSet()
                  .toList();
              countries.sort();

              return DropdownButtonFormField<String>(
                initialValue: controller.selectedCountry.value.isEmpty
                    ? null
                    : controller.selectedCountry.value,
                dropdownColor: dark ? AppColors.darkerGrey : AppColors.white,
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Iconsax.global),
                  border: const OutlineInputBorder(),
                  hintText: AppLocalizations.of(context).country,
                  suffixIcon: controller.selectedCountry.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () =>
                              controller.selectedCountry.value = '',
                        )
                      : null,
                ),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(isArabic ? 'جميع الدول' : 'All Countries'),
                  ),
                  ...countries.map((country) {
                    final displayName = _getLocalizedCountryName(
                      country,
                      isArabic,
                    );
                    return DropdownMenuItem(
                      value: country,
                      child: Text(displayName),
                    );
                  }),
                ],
                onChanged: (value) {
                  controller.selectedCountry.value = value ?? '';
                },
              );
            }),
            const SizedBox(height: AppSizes.spaceBtwItems),

            // City Filter
            Text(
              isArabic ? 'المدينة' : 'City',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Obx(() {
              final cities = controller.places
                  .map((p) => p.address.city)
                  .where((c) => c.isNotEmpty)
                  .toSet()
                  .toList();
              cities.sort();

              return DropdownButtonFormField<String>(
                initialValue: controller.selectedCity.value.isEmpty
                    ? null
                    : controller.selectedCity.value,
                dropdownColor: dark ? AppColors.darkerGrey : AppColors.white,
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Iconsax.building),
                  border: const OutlineInputBorder(),
                  hintText: isArabic ? 'المدينة' : 'City',
                  suffixIcon: controller.selectedCity.value.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () => controller.selectedCity.value = '',
                        )
                      : null,
                ),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(isArabic ? 'جميع المدن' : 'All Cities'),
                  ),
                  ...cities.map(
                    (city) => DropdownMenuItem(value: city, child: Text(city)),
                  ),
                ],
                onChanged: (value) {
                  controller.selectedCity.value = value ?? '';
                },
              );
            }),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Creator Filter
            Text(
              isArabic ? 'حسب المبدع' : 'By Creator',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            const CreatorFilterWidget(),
            const SizedBox(height: AppSizes.spaceBtwSections),
            // const SizedBox(height: AppSizes.spaceBtwSections),

            // Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      controller.resetFilters();
                      Navigator.pop(context);
                    },
                    child: Text(txt.reset),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceBtwItems),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(txt.apply),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.defaultSpace),
          ],
        ),
      ),
    );
  }

  String _getSortOptionText(PlaceSortOption option) {
    switch (option) {
      case PlaceSortOption.newest:
        return txt.newest;
      case PlaceSortOption.highestRating:
        return txt.highestRating;
      case PlaceSortOption.mostReviews:
        return txt.mostReviews;
      case PlaceSortOption.mostViewed:
        return txt.mostViewed;
      case PlaceSortOption.title:
        return txt.name;
      case PlaceSortOption.mostLiked:
        return txt.mostLiked;
    }
  }

  String _getLocalizedCountryName(String englishName, bool isArabic) {
    if (!isArabic) return englishName;
    return countryNamesAr[englishName] ?? englishName;
  }
}
