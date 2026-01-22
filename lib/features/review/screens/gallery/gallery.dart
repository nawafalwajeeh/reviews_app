import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/custom_shapes/containers/custom_search_bar.dart';
import 'package:reviews_app/features/review/controllers/gallery_controller.dart';
import 'package:reviews_app/features/review/screens/gallery/widgets/collection_section.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../../../common/widgets/icons/circular_icon.dart';
import '../../../../data/services/localization/localization_service.dart';
import '../../../../utils/constants/colors.dart';
import '../../../../utils/helpers/helper_functions.dart';
import 'widgets/all_photos.dart';
import 'widgets/recent_photos.dart';

class ImageGalleryScreen extends StatelessWidget {
  const ImageGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context);
    final _ = Get.put(GalleryController());

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200.0,
              floating: false,
              pinned: true,
              // leading: const BackButton(), // Corrected back arrow
              leading: IconButton(
                // onPressed: () => Get.back(),
                onPressed: () {
                  // if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                  // }
                },
                icon: AppCircularIcon(
                  icon: LocalizationService.instance.isRTL()
                      ? Iconsax.arrow_right
                      : Iconsax.arrow_left,
                  color: AppHelperFunctions.isDarkMode(context)
                      ? AppColors.white
                      : AppColors.dark,
                ),
              ),
              centerTitle: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  locale.gallery,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      'assets/images/content/banner.jpg', // Assuming a banner image exists, fallback to gradient if not
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              AppColors.primaryColor,
                              AppColors.primaryColor.withValues(alpha: 0.8),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              // child: Padding(
              //   padding: const EdgeInsets.symmetric(
              //     vertical: AppSizes.defaultSpace / 2,
              //   ),
              //   child: AppSearchContainer(
              //     text: AppLocalizations.of(context).searchPlaces,
              //     onTap: () => Get.to(() => SearchScreen()),
              //   ),
              // ),
              child: CustomSearchFieldWithUserAvatar(),
            ),
          ];
        },
        body: const GalleryContent(),
      ),
    );
  }
}

class GalleryContent extends StatelessWidget {
  const GalleryContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 24),
            const RecentPhotosSection(),
            const SizedBox(height: 24),
            const CollectionsSection(),
            const SizedBox(height: 24),
            const AllPhotosSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
