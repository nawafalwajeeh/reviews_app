import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/rounded_container.dart';
import 'package:reviews_app/features/review/screens/categories/category_places.dart'
    show CategoryPlacesScreen;
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../../features/review/models/category_model.dart'
    show CategoryModel;

class CategoryCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Color> gradientColors;
  final Color iconColor;
  final VoidCallback? onTap;
  final double height;
  final double width;
  final double titleSize;
  final int? placeCount;
  final String? categoryId;
  final String? heroTag;

  const CategoryCard({
    super.key,
    required this.title,
    required this.icon,
    required this.gradientColors,
    required this.iconColor,
    this.height = 60,
    this.width = 60,
    this.titleSize = 55,
    this.onTap,
    this.placeCount,
    this.categoryId,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap:
          onTap ??
          () => Get.to(
            () => CategoryPlacesScreen(category: CategoryModel.empty()),
          ),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              AppRoundedContainer(
                width: width,
                height: height,
                radius: AppSizes.cardRadiusLg,
                gradient: LinearGradient(
                  colors: gradientColors,
                  begin: Alignment.bottomRight,
                  end: Alignment.topLeft,
                ),
                child: Hero(
                  tag:
                      heroTag ??
                      'category_icon_${categoryId ?? (title.isNotEmpty ? title : UniqueKey().toString())}',
                  child: Icon(icon, color: iconColor, size: AppSizes.iconMd),
                ),
              ),
              if (placeCount != null && placeCount! > 0)
                Positioned(
                  right: -5,
                  top: -5,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: dark ? AppColors.dark : AppColors.white,
                        width: 1.5,
                      ),
                    ),
                    child: Text(
                      placeCount! > 99 ? '99+' : placeCount.toString(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwItems / 2),
          SizedBox(
            width: titleSize,
            child: Text(
              title,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: Theme.of(context).textTheme.labelMedium?.apply(
                color: dark ? AppColors.white : AppColors.dark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
