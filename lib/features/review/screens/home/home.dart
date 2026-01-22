import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/custom_search_bar.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/primary_header_container.dart';
import 'package:reviews_app/common/widgets/texts/section_heading.dart';
import 'package:reviews_app/features/review/screens/home/widgets/home_trendings.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/constants/sizes.dart';
import '../../controllers/notification_controller.dart';
import '../../controllers/place_controller.dart';
import '../creator/creators_screen.dart';
import 'widgets/business_card.dart';
import 'widgets/home_appbar.dart';
import 'widgets/home_banner.dart';
import 'widgets/home_categories.dart';
import 'widgets/home_creators.dart';
import 'widgets/home_posts.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();

    // REDUNDANT SAFETY CHECK:
    // This ensures that even if NavigationMenu's trigger was too early or missed,
    // the first screen the user sees will attempt to push the pending navigation.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isRegistered<NotificationController>()) {
        NotificationController.instance.processPendingNavigation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<PlaceController>()
        ? PlaceController.instance
        : Get.put(PlaceController());
    final txt = AppLocalizations.of(context);

    return GestureDetector(
      onTap: () {},
      child: Scaffold(
        body: RefreshIndicator(
          onRefresh: () async {
            await controller.refreshAll();
            NotificationController.instance.loadUserNotifications();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppPrimaryHeaderContainer(
                  child: Column(
                    children: [
                      /// -- AppBar
                      const HomeAppBar(),
                      // const SizedBox(height: AppSizes.spaceBtwSections),
                      const SizedBox(height: AppSizes.spaceBtwItems),

                      /// -- SearchBar
                      CustomSearchFieldWithUserAvatar(),
                      const SizedBox(height: AppSizes.spaceBtwItems),

                      /// -- Creators
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: AppSizes.defaultSpace,
                        ),
                        child: Column(
                          children: [
                            AppSectionHeading(
                              // title: 'Popular Creators',
                              title: txt.popularCreators,
                              showActionButton: true,
                              textColor: AppColors.white,
                              buttonTitle: txt.viewAll,
                              onPressed: () => Get.to(() => CreatorsScreen()),
                              buttonTextStyle: TextStyle(
                                color: AppColors.white,
                              ),
                            ),
                            const SizedBox(height: AppSizes.spaceBtwItems / 2),

                            /// Creators
                            const HomeCreators(),
                          ],
                        ),
                      ),
                      SizedBox(height: AppSizes.spaceBtwSections),
                    ],
                  ),
                ),

                /// -- Categories
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.defaultSpace,
                  ),
                  child: Column(
                    children: [
                      AppSectionHeading(
                        // title: 'Popular Categories',
                        title: txt.popularCategories,
                        showActionButton: false,
                      ),
                      SizedBox(height: AppSizes.spaceBtwItems),

                      /// -- Categories
                      HomeCategories(),
                    ],
                  ),
                ),
                const SizedBox(height: AppSizes.spaceBtwSections),

                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.defaultSpace,
                  ),
                  child:
                      /// -- Banner Carousel
                      const HomeBanner(),
                ),

                /// -- Business Card
                const SizedBox(height: AppSizes.spaceBtwSections),
                BusinessCard(),
                const SizedBox(height: AppSizes.spaceBtwSections),

                /// -- Trendings
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.defaultSpace,
                  ),
                  child: Column(
                    children: [
                      AppSectionHeading(
                        // title: 'Trending',
                        title: txt.trendingPlaces,
                        showActionButton: false,
                      ),
                      SizedBox(height: AppSizes.spaceBtwItems),

                      /// -- Trendings
                      const HomeTrendings(),

                      const SizedBox(height: AppSizes.spaceBtwItems),
                    ],
                  ),
                ),

                /// -- Latest Posts
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSizes.defaultSpace,
                  ),
                  child: Column(
                    children: [
                      AppSectionHeading(
                        title: txt.latestPosts,

                        // title:'Latest Posts',
                        showActionButton: false,
                      ),
                      const SizedBox(height: AppSizes.spaceBtwItems),
                      const HomePosts(),
                    ],
                  ),
                ),

                const SizedBox(height: AppSizes.spaceBtwSections),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


