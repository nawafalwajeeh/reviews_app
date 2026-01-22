import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/review/models/category_mapper.dart'
    show CategoryMapper;
import 'package:reviews_app/features/review/models/category_model.dart';
import 'package:reviews_app/features/review/screens/categories/all_categories.dart';
import 'package:reviews_app/utils/constants/sizes.dart';

import '../../../../data/services/category/category_translation_service.dart';
import '../../../../features/review/controllers/place_controller.dart';
import '../../../../features/review/screens/categories/category_places.dart';
import '../../../../localization/app_localizations.dart';
import '../../layouts/grid_layout.dart';
import 'category_card.dart';

class CategoryGridList extends StatelessWidget {
  final List<CategoryModel> categories;
  final int? limit;
  final bool showCounts; // Add this parameter

  const CategoryGridList({
    super.key,
    required this.categories,
    this.limit,
    this.showCounts = true,
  });

  @override
  Widget build(BuildContext context) {
    final bool shouldShowMore = limit != null && categories.length > limit!;
    final int displayCount = shouldShowMore ? limit! : categories.length;
    // final categoryController = Get.find<CategoryController>();
    final placeController = Get.isRegistered<PlaceController>()
        ? Get.find<PlaceController>()
        : PlaceController();

    // return Obx(() {
    // final categoryController = Get.find<CategoryController>();

    return AppGridLayout(
      itemCount: displayCount,
      crossAxisCount: 4,
      childAspectRatio: 0.85,
      mainAxisSpacing: AppSizes.spaceBtwItems,
      crossAxisSpacing: AppSizes.spaceBtwItems,

      itemBuilder: (context, index) {
        if (shouldShowMore && index == limit! - 1) {
          return CategoryCard(
            title: AppLocalizations.of(context).viewAll,
            icon: Icons.more_horiz_rounded,
            gradientColors: const [Color(0xFFBEE6D8), Color(0xFFA0C1FF)],
            iconColor: const Color(0xFF2D3A64),
            onTap: () => Get.to(() => const AllCategoriesScreen()),
          );
        }

        final category = categories[index];
        // final count = showCounts ? categoryController.categoryCounts[category.id] ?? 0 : null;

        if (showCounts) {
          final count = placeController.places
              .where((place) => place.categoryId == category.id)
              .length;

          // return StreamBuilder<int>(
          //   stream: PlaceRepository.instance.getCategoryPlaceCountStream(
          //     category.id,
          //   ),
          //   initialData: categoryController.categoryCounts[category.id] ?? 0,
          //   builder: (context, snapshot) {
          //     final count = snapshot.data;
          //     return CategoryCard(
          //       title: CategoryTranslationService().getTranslatedNameInContext(
          //         category.name,
          //         context,
          //       ),
          //       icon: CategoryMapper.getIcon(category.iconKey),
          //       gradientColors: CategoryMapper.getGradientColors(
          //         category.gradientKey,
          //       ),
          //       iconColor: CategoryMapper.getIconColor(category.iconColorValue),
          //       placeCount: count,
          //       onTap: () {
          //         Get.to(() => CategoryPlacesScreen(category: category));
          //       },
          //     );
          //   },
          // );
          return CategoryCard(
            title: CategoryTranslationService().getTranslatedNameInContext(
              category.name,
              context,
            ),
            icon: CategoryMapper.getIcon(category.iconKey),
            gradientColors: CategoryMapper.getGradientColors(
              category.gradientKey,
            ),
            iconColor: CategoryMapper.getIconColor(category.iconColorValue),
            placeCount: count,
            categoryId: category.id,
            onTap: () {
              Get.to(() => CategoryPlacesScreen(category: category));
            },
          );
        }

        return CategoryCard(
          title: CategoryTranslationService().getTranslatedNameInContext(
            category.name,
            context,
          ),
          icon: CategoryMapper.getIcon(category.iconKey),
          gradientColors: CategoryMapper.getGradientColors(
            category.gradientKey,
          ),
          iconColor: CategoryMapper.getIconColor(category.iconColorValue),
          placeCount: null,
          categoryId: category.id,
          onTap: () {
            Get.to(() => CategoryPlacesScreen(category: category));
          },
        );
      },
    );
    // });
  }
}
