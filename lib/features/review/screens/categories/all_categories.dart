import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../../../common/widgets/appbar/appbar.dart';
import '../../../../common/widgets/place/category/category_grid_list.dart';
import '../../../../common/widgets/shimmers/category_grid_shimmer.dart';
import '../../../../utils/constants/sizes.dart';
import '../../controllers/category_controller.dart';

class AllCategoriesScreen extends StatelessWidget {
  const AllCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CategoryController.instance;

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        // title: Text('All Categories'),
        title: Text(AppLocalizations.of(context).allCategories),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            children: [
              /// Search Bar
              TextField(
                controller: controller.categorySearchController,
                onChanged: (value) =>
                    controller.searchCategories(value, context),
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context).search,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Obx(
                    () => controller.categorySearchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => controller.clearSearch(),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              Obx(() {
                // HANDLE LOADING STATE
                if (controller.isLoading.value) {
                  return const CategoryGridShimmer(
                    itemCount: 20,
                    crossAxisCount: 4,
                  );
                }

                final categoriesList =
                    controller.categorySearchQuery.value.isEmpty
                    ? controller.allCategories
                    : controller.filteredCategories;

                // HANDLE EMPTY/ERROR STATE
                if (categoriesList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: AppSizes.spaceBtwSections),
                        Icon(
                          Icons.search_off,
                          size: 60,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        Text(
                          AppLocalizations.of(context).noCategoriesFound,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  );
                }

                // SHOW DATA
                return CategoryGridList(categories: categoriesList);
              }),
            ],
          ),
        ),
      ),
    );
  }
}
