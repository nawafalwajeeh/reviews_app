import 'package:flutter/material.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/device/device_utility.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

class CustomTabBar extends StatelessWidget implements PreferredSizeWidget {
  /// If you want to add a backgroundColor to tabs you have to wrap them in Material Widget
  /// To do that we need [PreferredSizeWidget] and that's why created custom class
  const CustomTabBar({super.key, required this.tabs, this.trailing});

  final List<Widget> tabs;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);

    return Material(
      color: dark ? AppColors.black : AppColors.white,
      child: Row(
        children: [
          Expanded(
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              indicatorSize: TabBarIndicatorSize.tab,
              // indicator: BoxDecoration(
              //   borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
              //   color: AppColors.primaryColor,
              // ),
              indicatorColor: AppColors.primaryColor,
              labelPadding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spaceBtwItems,
              ),
              indicatorPadding: const EdgeInsets.symmetric(
                horizontal: 4,
                vertical: 6,
              ),
              labelColor: AppColors.white,
              unselectedLabelColor: AppColors.darkGrey,
              labelStyle: Theme.of(
                context,
              ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold),
              unselectedLabelStyle: Theme.of(context).textTheme.titleSmall,
              indicatorWeight: 3,
              // indicatorWeight: 0.1,
              tabs: tabs,
            ),
          ),
          if (trailing != null) ...[
            // const SizedBox(width: AppSizes.spaceBtwItems / 2),
            trailing!,
            const SizedBox(width: AppSizes.spaceBtwItems),
          ],
        ],
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(AppDeviceUtils.getAppBarHeight());
}


/*
Expanded(
                              child: TabBar(
                                controller: _tabController,
                                isScrollable: true,
                                indicatorColor: AppColors.primaryColor,
                                indicatorWeight: 3,
                                indicatorSize: TabBarIndicatorSize.label,
                                indicatorPadding: const EdgeInsets.only(
                                  bottom: 4,
                                ),
                                labelColor: AppColors.primaryColor,
                                unselectedLabelColor: isDark
                                    ? AppColors.lightGrey
                                    : AppColors.darkGrey,
                                labelStyle: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                unselectedLabelStyle: Theme.of(
                                  context,
                                ).textTheme.bodyLarge?.copyWith(fontSize: 14),
                                tabs: _categoryController.categoryModels.map((
                                  category,
                                ) {
                                  return Tab(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        category.getLocalizedName(context),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),

*/