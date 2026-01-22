import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';

class CreatorFilterWidget extends StatelessWidget {
  const CreatorFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final creatorsController = Get.put(CreatorsController());
    final placeController = PlaceController.instance;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          if (creatorsController.isLoading.value &&
              creatorsController.allCreators.isEmpty) {
            return _buildSkeletonLoader();
          }

          if (creatorsController.allCreators.isEmpty) {
            return const SizedBox.shrink();
          }

          return SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: creatorsController.allCreators.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  // "All" Option
                  return Obx(() {
                    final isSelected =
                        placeController.selectedCreatorId.value.isEmpty;
                    return _buildCreatorAvatar(
                      context,
                      id: '',
                      // name: 'All',
                      name: txt.all,
                      imageUrl: '',
                      isSelected: isSelected,
                      onTap: () => placeController.selectedCreatorId.value = '',
                      isAll: true,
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
                      placeController.selectedCreatorId.value == creator.id;
                  return _buildCreatorAvatar(
                    context,
                    id: creator.id ?? '',
                    name: creator.fullName,
                    imageUrl: creator.profilePicture,
                    isSelected: isSelected,
                    onTap: () => placeController.selectedCreatorId.value =
                        creator.id ?? '',
                    isTopMaker: isTopMaker,
                  );
                });
              },
            ),
          );
        }),
      ],
    );
  }

  Widget _buildCreatorAvatar(
    BuildContext context, {
    required String id,
    required String name,
    required String imageUrl,
    required bool isSelected,
    required VoidCallback onTap,
    bool isAll = false,
    bool isTopMaker = false,
  }) {
    final dark = AppHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70,
        margin: const EdgeInsets.only(right: AppSizes.md),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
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
                    radius: 28,
                    backgroundColor: isAll
                        ? AppColors.primaryColor.withValues(alpha: 0.1)
                        : (dark
                              ? AppColors.darkerGrey
                              : AppColors.grey.withValues(alpha: 0.1)),
                    backgroundImage: (!isAll && imageUrl.isNotEmpty)
                        ? NetworkImage(imageUrl)
                        : null,
                    child: (isAll || imageUrl.isEmpty)
                        ? Icon(
                            isAll ? Icons.group_outlined : Icons.person,
                            color: isSelected
                                ? AppColors.primaryColor
                                : AppColors.grey,
                          )
                        : null,
                  ),
                ),
                if (isTopMaker && !isAll)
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
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: isSelected
                    ? AppColors.primaryColor
                    : (dark ? AppColors.light : AppColors.dark),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: 5,
        itemBuilder: (_, _) => Container(
          width: 70,
          margin: const EdgeInsets.only(right: AppSizes.md),
          child: Column(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.grey.withValues(alpha: 0.1),
              ),
              const SizedBox(height: 8),
              Container(
                width: 50,
                height: 10,
                color: Colors.grey.withValues(alpha: 0.1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
