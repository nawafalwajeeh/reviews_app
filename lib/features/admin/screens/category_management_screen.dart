import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/admin/controllers/admin_category_controller.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/common/widgets/shimmers/list_tile_shimmer.dart';

import 'package:reviews_app/features/review/models/category_mapper.dart';
import 'package:reviews_app/features/review/models/category_model.dart';

import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/features/review/screens/categories/category_places.dart';

class CategoryManagementScreen extends StatelessWidget {
  final String? initialSearch;
  const CategoryManagementScreen({super.key, this.initialSearch});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminCategoryController());

    // Handle initial search
    if (initialSearch != null && initialSearch!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.filterCategories(initialSearch!, context: context);
      });
    }
    final userController = UserController.instance;
    final isSuperAdmin = userController.user.value.role == 'superAdmin';

    // Only Super Admin can access - Verified by Role
    if (!isSuperAdmin) {
      return Scaffold(
        appBar: const CustomAppBar(showBackArrow: true),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Iconsax.lock, size: 80, color: Colors.grey[400]),
              const SizedBox(height: 16),
              Text(
                txt.superAdminAccessRequired,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(txt.categoryManagement),
        actions: [
          IconButton(
            onPressed: () => controller.isRearrangeMode.toggle(),
            icon: Obx(
              () => Icon(
                controller.isRearrangeMode.value
                    ? Iconsax.sort
                    : Iconsax.textalign_justifyleft,
                color: controller.isRearrangeMode.value
                    ? AppColors.primaryColor
                    : null,
              ),
            ),
            tooltip: txt.toggleReorderMode,
          ),
          IconButton(
            onPressed: () => controller.fetchCategories(),
            icon: const Icon(Iconsax.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateCategoryDialog(context, controller),
        icon: const Icon(Icons.add),
        label: Text(txt.createCategory),
        backgroundColor: AppColors.primaryColor,
      ),
      body: Column(
        children: [
          // Professional Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSizes.defaultSpace),
            child: TextField(
              onChanged: (value) {
                AppHelperFunctions.debounce('category_search', () {
                  controller.filterCategories(value, context: context);
                }, duration: const Duration(milliseconds: 300));
              },
              decoration: InputDecoration(
                hintText: txt.searchCategories,
                prefixIcon: const Icon(Iconsax.search_normal),
                suffixIcon: IconButton(
                  icon: const Icon(Iconsax.close_circle),
                  onPressed: () {
                    controller.filterCategories('', context: context);
                  },
                ),
                filled: true,
                fillColor: AppHelperFunctions.isDarkMode(context)
                    ? AppColors.darkContainer
                    : AppColors.lightContainer,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Pro Analytics Header
          Obx(() {
            final placeController = Get.put(PlaceController());
            return Container(
              margin: const EdgeInsets.symmetric(
                horizontal: AppSizes.defaultSpace,
              ),
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildHeaderStat(
                    txt.categories,
                    controller.categories.length,
                  ),
                  _buildHeaderStat(
                    txt.totalPlaces,
                    placeController.places.length,
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: AppSizes.md),

          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: 8,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.defaultSpace,
                  ),
                  itemBuilder: (_, __) => const Padding(
                    padding: EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
                    child: AppListTileShimmer(),
                  ),
                );
              }

              if (controller.categories.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Iconsax.category, size: 80, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(txt.noCategoriesFound),
                      if (controller.searchQuery.value.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            controller.filterCategories('', context: context);
                          },
                          child: Text(txt.clearSearch),
                        ),
                    ],
                  ),
                );
              }

              final content = ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.defaultSpace,
                  0,
                  AppSizes.defaultSpace,
                  AppSizes.defaultSpace * 4,
                ),
                physics: const ClampingScrollPhysics(),
                itemCount: controller.categories.length,
                itemBuilder: (context, index) => _buildCategoryTile(
                  context,
                  controller,
                  controller.categories[index],
                ),
              );

              if (controller.isRearrangeMode.value) {
                return ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSizes.defaultSpace,
                    0,
                    AppSizes.defaultSpace,
                    AppSizes.defaultSpace * 4,
                  ),
                  physics: const ClampingScrollPhysics(),
                  itemCount: controller.categories.length,
                  onReorder: controller.updateSortOrder,
                  itemBuilder: (context, index) => _buildCategoryTile(
                    context,
                    controller,
                    controller.categories[index],
                    isReorderable: true,
                  ),
                );
              }

              return content;
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryColor,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildCategoryTile(
    BuildContext context,
    AdminCategoryController controller,
    CategoryModel category, {
    bool isReorderable = false,
  }) {
    final isVisible = category.isVisible;
    final iconData = CategoryMapper.getIcon(category.iconKey);
    final dark = AppHelperFunctions.isDarkMode(context);

    // Calculate count from PlaceController
    final placeController = Get.find<PlaceController>();
    final currentCount = placeController.places
        .where((place) => place.categoryId == category.id)
        .length;

    return Card(
      key: ValueKey(category.id),
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () => Get.to(() => CategoryPlacesScreen(category: category)),
        contentPadding: const EdgeInsets.all(8),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isReorderable) ...[
              const Icon(Icons.drag_handle, color: Colors.grey),
              const SizedBox(width: 12),
            ],
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isVisible
                    ? AppColors.primaryColor.withValues(alpha: 0.1)
                    : Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                iconData,
                color: isVisible ? AppColors.primaryColor : Colors.grey,
                size: 24,
              ),
            ),
          ],
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                category.getName(context),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: isVisible ? null : Colors.grey,
                ),
              ),
            ),
            if (currentCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: dark
                      ? AppColors.white.withValues(alpha: 0.15)
                      : AppColors.dark.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  currentCount.toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: dark ? AppColors.white : AppColors.dark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          '${txt.orderLabel(category.order.toString())} • ${txt.idLabel(category.id)}',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              onPressed: () =>
                  _showEditCategoryDialog(context, controller, category),
              icon: const Icon(Iconsax.edit, color: Colors.blue),
              tooltip: txt.edit,
            ),
            IconButton(
              onPressed: () =>
                  controller.toggleVisibility(category.id, isVisible),
              icon: Icon(
                isVisible ? Iconsax.eye : Iconsax.eye_slash,
                color: isVisible ? Colors.green : Colors.grey,
              ),
              tooltip: isVisible ? txt.hide : txt.show,
            ),
            IconButton(
              onPressed: () => _deleteCategory(
                context,
                controller,
                category.id,
                category.getName(context),
              ),
              icon: const Icon(Iconsax.trash, color: Colors.red),
              tooltip: txt.delete,
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateCategoryDialog(
    BuildContext context,
    AdminCategoryController controller,
  ) {
    final nameEnController = TextEditingController();
    final nameArController = TextEditingController();
    final singularNameEnController = TextEditingController();
    final singularNameArController = TextEditingController();

    final RxString selectedIcon = 'star'.obs;
    final allIcons = CategoryMapper.allIcons;

    Get.defaultDialog(
      title: txt.createCategory,
      titleStyle: const TextStyle(fontWeight: FontWeight.bold),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // English Name
                TextField(
                  controller: nameEnController,
                  decoration: InputDecoration(
                    labelText: txt.categoryNameEn,
                    hintText: txt.categoryNameEnHint,
                    prefixIcon: const Icon(Iconsax.text_block),
                  ),
                ),
                const SizedBox(height: 12),
                // Arabic Name
                TextField(
                  controller: nameArController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: txt.categoryNameAr,
                    hintText: txt.categoryNameArHint,
                    prefixIcon: const Icon(Iconsax.translate),
                  ),
                ),
                const SizedBox(height: 12),

                // Singular English Name
                TextField(
                  controller: singularNameEnController,
                  decoration: InputDecoration(
                    labelText: txt.singularNameEn,
                    hintText: txt.categorySingularEnHint,
                    prefixIcon: const Icon(Iconsax.text_block),
                  ),
                ),
                const SizedBox(height: 12),

                // Singular Arabic Name
                TextField(
                  controller: singularNameArController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: txt.singularNameAr,
                    hintText: txt.categorySingularArHint,
                    prefixIcon: const Icon(Iconsax.translate),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  txt.selectIcon,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),

                // Icon Picker Grid
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: allIcons.length,
                    itemBuilder: (context, index) {
                      final key = allIcons.keys.elementAt(index);
                      final icon = allIcons[key];

                      return Obx(
                        () => InkWell(
                          onTap: () {
                            selectedIcon.value = key;
                            AppHelperFunctions.triggerHapticFeedback();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: selectedIcon.value == key
                                  ? AppColors.primaryColor.withValues(
                                      alpha: 0.1,
                                    )
                                  : Colors.transparent,
                              border: Border.all(
                                color: selectedIcon.value == key
                                    ? AppColors.primaryColor
                                    : Colors.grey.withValues(alpha: 0.1),
                                width: selectedIcon.value == key ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              icon,
                              size: 20,
                              color: selectedIcon.value == key
                                  ? AppColors.primaryColor
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      textConfirm: txt.createCategory,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      buttonColor: AppColors.primaryColor,
      onConfirm: () {
        if (nameEnController.text.trim().isNotEmpty &&
            nameArController.text.trim().isNotEmpty) {
          Get.back();
          controller.createCategory(
            nameEnController.text.trim(),
            nameArController.text.trim(),
            singularNameEnController.text.trim(),
            singularNameArController.text.trim(),
            selectedIcon.value,
          );
        } else {
          AppLoaders.warningSnackBar(
            title: txt.requiredFields,
            message: txt.enterEnglishAndArabicNames,
          );
        }
      },
      onCancel: () => Get.back(),
    );
  }

  void _showEditCategoryDialog(
    BuildContext context,
    AdminCategoryController controller,
    CategoryModel category,
  ) {
    // PRE-FILL DATA - Essential for Pro Standard (Keeping legacy clean)
    final nameEnController = TextEditingController(text: category.nameEn);
    final nameArController = TextEditingController(text: category.nameAr);
    final singularNameEnController = TextEditingController(
      text: category.singularNameEn,
    );
    final singularNameArController = TextEditingController(
      text: category.singularNameAr,
    );

    // Default selected icon from model
    final RxString selectedIcon = category.iconKey.obs;
    final allIcons = CategoryMapper.allIcons; // Use all available icons

    Get.defaultDialog(
      title: txt.editCategory,
      titleStyle: const TextStyle(fontWeight: FontWeight.bold),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          // Fix Overflow Issue
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // English Name
                TextField(
                  controller: nameEnController,
                  decoration: InputDecoration(
                    labelText: txt.categoryNameEn,
                    hintText: txt.categoryNameEnHint,
                    prefixIcon: const Icon(Iconsax.text_block),
                  ),
                ),
                const SizedBox(height: 12),
                // Arabic Name
                TextField(
                  controller: nameArController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: txt.categoryNameAr,
                    hintText: txt.categoryNameArHint,
                    prefixIcon: const Icon(Iconsax.translate),
                  ),
                ),
                const SizedBox(height: 12),

                // Singular English Name
                TextField(
                  controller: singularNameEnController,
                  decoration: InputDecoration(
                    labelText: txt.singularNameEn,
                    hintText: txt.categorySingularEnHint,
                    prefixIcon: const Icon(Iconsax.text_block),
                  ),
                ),
                const SizedBox(height: 12),

                // Singular Arabic Name
                TextField(
                  controller: singularNameArController,
                  textDirection: TextDirection.rtl,
                  decoration: InputDecoration(
                    labelText: txt.singularNameAr,
                    hintText: txt.categorySingularArHint,
                    prefixIcon: const Icon(Iconsax.translate),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  txt.selectIcon,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),

                // Icon Picker Grid - Expanded & Filterable? (Simple Grid for now)
                Container(
                  height: 300, // Even more space for the expanded list
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 5,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                    itemCount: allIcons.length,
                    itemBuilder: (context, index) {
                      final key = allIcons.keys.elementAt(index);
                      final icon = allIcons[key];

                      return Obx(
                        () => InkWell(
                          onTap: () {
                            selectedIcon.value = key;
                            AppHelperFunctions.triggerHapticFeedback();
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: selectedIcon.value == key
                                  ? AppColors.primaryColor.withValues(
                                      alpha: 0.1,
                                    )
                                  : Colors.transparent,
                              border: Border.all(
                                color: selectedIcon.value == key
                                    ? AppColors.primaryColor
                                    : Colors.grey.withValues(alpha: 0.1),
                                width: selectedIcon.value == key ? 2 : 1,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              icon,
                              size: 20,
                              color: selectedIcon.value == key
                                  ? AppColors.primaryColor
                                  : Colors.grey,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      textConfirm: txt.updateCategory,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      buttonColor: AppColors.primaryColor,
      onConfirm: () {
        if (nameEnController.text.trim().isNotEmpty &&
            nameArController.text.trim().isNotEmpty) {
          Get.back();
          controller.updateCategory(
            id: category.id,
            nameEn: nameEnController.text.trim(),
            nameAr: nameArController.text.trim(),
            singularNameEn: singularNameEnController.text.trim(),
            singularNameAr: singularNameArController.text.trim(),
            icon: selectedIcon.value,
          );
        } else {
          AppLoaders.warningSnackBar(
            title: txt.requiredFields,
            message: txt.enterEnglishAndArabicNames,
          );
        }
      },
      onCancel: () => Get.back(),
    );
  }

  void _deleteCategory(
    BuildContext context,
    AdminCategoryController controller,
    String id,
    String name,
  ) {
    Get.defaultDialog(
      title: txt.deleteCategory,
      middleText: txt.deleteCategoryConfirm(name),
      textConfirm: txt.delete,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back();
        controller.deleteCategory(id);
      },
      onCancel: () => Get.back(),
    );
  }
}
