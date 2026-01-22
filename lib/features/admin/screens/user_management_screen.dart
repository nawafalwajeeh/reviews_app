import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/admin/controllers/admin_user_controller.dart';
import 'package:reviews_app/features/admin/screens/widgets/admin_user_card.dart';
import 'package:reviews_app/common/widgets/shimmers/list_tile_shimmer.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

class UserManagementController extends GetxController {
  final _adminUserController = Get.put(AdminUserController());
  final String? initialSearch;

  UserManagementController({this.initialSearch});

  @override
  void onInit() {
    super.onInit();
    _adminUserController.fetchUsers();
    if (initialSearch != null && initialSearch!.isNotEmpty) {
      _adminUserController.searchUsers(initialSearch!);
    }
  }

  void searchUsers(String query) {
    _adminUserController.searchUsers(query);
  }
}

class UserManagementScreen extends StatelessWidget {
  final String? initialSearch;
  const UserManagementScreen({super.key, this.initialSearch});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      UserManagementController(initialSearch: initialSearch),
    );
    final loc = AppLocalizations.of(context);
    final dark = AppHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(loc.userManagement),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          children: [
            // Premium Search Bar (Pro Implementation)
            TextField(
              onChanged: (value) {
                AppHelperFunctions.debounce(
                  'user_search',
                  () => controller.searchUsers(value),
                );
              },
              decoration: InputDecoration(
                prefixIcon: const Icon(Iconsax.search_normal),
                hintText: loc.searchUserHint,
                suffixIcon: IconButton(
                  icon: const Icon(Iconsax.close_circle),
                  onPressed: () {
                    controller.searchUsers('');
                  },
                ),
                filled: true,
                fillColor: dark
                    ? AppColors.darkContainer
                    : AppColors.lightContainer,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // User List
            Expanded(
              child: Obx(() {
                final adminController = AdminUserController.instance;
                if (adminController.isLoading.value) {
                  return ListView.builder(
                    itemCount: 8,
                    itemBuilder: (_, _) => const Padding(
                      padding: EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
                      child: AppListTileShimmer(),
                    ),
                  );
                }

                if (adminController.users.isEmpty) {
                  return Center(child: Text(loc.noUsersFound));
                }

                return ListView.separated(
                  itemCount: adminController.users.length,
                  separatorBuilder: (_, index) =>
                      const SizedBox(height: AppSizes.spaceBtwItems),
                  itemBuilder: (context, index) {
                    final user = adminController.users[index];
                    return AdminUserCard(user: user);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
