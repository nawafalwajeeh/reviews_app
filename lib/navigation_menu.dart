import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/features/review/screens/home/home.dart';
import 'package:reviews_app/features/review/screens/map/place_map.dart';
import 'package:reviews_app/features/review/screens/place/places_screen.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'features/personalization/screens/settings/settings.dart';
import 'features/review/screens/posts/posts.dart';
import 'features/review/screens/wishlist/wishlist.dart';
import 'localization/app_localizations.dart';
// import 'features/chat/controllers/chat_controller.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart'
    as review;
import 'package:reviews_app/common/widgets/popups/daily_welcome_popup.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:get_storage/get_storage.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    final txt = AppLocalizations.of(context);
    final dark = AppHelperFunctions.isDarkMode(context);

    return Obx(
      () => Scaffold(
        bottomNavigationBar: NavigationBar(
          height: 80,
          elevation: 0,
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) =>
              controller.selectedIndex.value = index,
          backgroundColor: dark ? AppColors.black : AppColors.white,
          indicatorColor: dark
              ? AppColors.white.withValues(alpha: 0.1)
              : AppColors.black.withValues(alpha: 0.1),

          // destinations: const [
          //   NavigationDestination(icon: Icon(Iconsax.home), label: 'Home'),
          //   NavigationDestination(icon: Icon(Iconsax.image), label: 'Places'),
          //   NavigationDestination(icon: Icon(Iconsax.location), label: 'Map'),
          //   NavigationDestination(icon: Icon(Iconsax.heart), label: 'Wishlist'),
          //   NavigationDestination(icon: Icon(Iconsax.user), label: 'You'),
          // ],
          destinations: [
            NavigationDestination(
              icon: const Icon(Iconsax.home),
              label: txt.navigationHome,
            ),
            NavigationDestination(
              // icon: const Icon(Iconsax.image),
              icon: const Icon(Icons.location_city_outlined),
              label: txt.navigationPlaces,
            ),
            NavigationDestination(
              icon: const Icon(Iconsax.location),
              label: txt.navigationMap,
            ),
            NavigationDestination(
              // icon: const Icon(Iconsax.heart),
              icon: const Icon(Icons.article_outlined),
              label: txt.navigationPosts,
              // label: 'المدونه',
            ),
            NavigationDestination(
              // icon: const Icon(Iconsax.heart),
              icon: const Icon(Iconsax.bookmark_2),
              label: txt.navigationWishlist,
            ),
            NavigationDestination(
              icon: const Icon(Iconsax.user),
              label: txt.you,
            ),
          ],
        ),

        /// -- body
        body: controller.screens[controller.selectedIndex.value],
      ),
    );
  }
}

/// -- Navigation Controller
class NavigationController extends GetxController {
  static NavigationController get instance => Get.find();

  @override
  void onReady() {
    super.onReady();
    // Pro-level: Check for pending notifications when the main UI is ready
    // if (Get.isRegistered<review.NotificationController>()) {
    //   review.NotificationController.instance.processPendingNavigation();
    // }
    Future.delayed(const Duration(milliseconds: 500), () {
      if (Get.isRegistered<review.NotificationController>()) {
        review.NotificationController.instance.processPendingNavigation();
      }
      _checkAndShowDailyPopup();
    });
  }

  void _checkAndShowDailyPopup([int retryCount = 0]) {
    try {
      final storage = GetStorage();
      final String lastShownTimestampStr =
          storage.read('last_welcome_popup_timestamp') ?? '';

      final DateTime now = DateTime.now();
      bool shouldShow = false;

      if (lastShownTimestampStr.isEmpty) {
        shouldShow = true;
      } else {
        final DateTime lastShownTime = DateTime.parse(lastShownTimestampStr);
        final Duration difference = now.difference(lastShownTime);
        if (difference.inHours >= 5) {
          shouldShow = true;
        } else {
          debugPrint(
            'WelcomePopup: Not showing. Last shown ${difference.inHours} hours ago (needs 5+).',
          );
        }
      }

      if (shouldShow) {
        debugPrint('WelcomePopup: Attempting to show popup...');

        // 1. Get the current user from UserController
        if (!Get.isRegistered<UserController>()) {
          debugPrint('WelcomePopup: UserController not registered, skipping.');
          return;
        }

        final user = UserController.instance.user.value;

        // 2. Ensure user records are fetched (not empty)
        if (user.id!.isEmpty && retryCount < 5) {
          debugPrint('WelcomePopup: User not yet fetched. Retrying...');
          Future.delayed(
            const Duration(seconds: 2),
            () => _checkAndShowDailyPopup(retryCount + 1),
          );
          return;
        }

        bool success = false;
        final context = Get.overlayContext;
        if (context != null && user.id!.isNotEmpty) {
          success = DailyWelcomePopup.show(context, user);
        } else {
          debugPrint('WelcomePopup: Context null or User id empty');
        }

        if (success) {
          storage.write('last_welcome_popup_timestamp', now.toIso8601String());
          debugPrint('WelcomePopup: Popup show called successfully.');
        } else if (retryCount < 5) {
          debugPrint('WelcomePopup: Failed to show. Retrying in 3s...');
          Future.delayed(
            const Duration(seconds: 3),
            () => _checkAndShowDailyPopup(retryCount + 1),
          );
        } else {
          debugPrint('WelcomePopup: Max retries reached or fatal error.');
        }
      }
    } catch (e) {
      debugPrint('WelcomePopup Error: $e');
    }
  }

  /// -- Variables
  final RxInt selectedIndex = 0.obs;

  /// -- Screens list
  final screens = const [
    HomeScreen(),
    AllPlacesScreen(),
    PlacesMapScreen(),
    PostsScreen(),
    FavouriteScreen(),
    SettingsScreen(),
  ];
}
