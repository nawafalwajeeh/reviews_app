import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:intl/intl.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/admin/controllers/admin_user_controller.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/localization/app_localizations.dart';

class AnonymousUsersScreen extends StatelessWidget {
  const AnonymousUsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AdminUserController());
    final userController = UserController.instance;
    final isSuperAdmin = userController.user.value.role == 'superAdmin';
    final loc = AppLocalizations.of(context);
    final txt = loc; // Alias for mixed usage if needed, or rely on global

    // Fetch on init
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchUsers(anonymousOnly: true);
    });

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(loc.anonymousUsers),
        actions: [
          IconButton(
            onPressed: () => controller.fetchUsers(anonymousOnly: true),
            icon: const Icon(Iconsax.refresh),
          ),
          if (isSuperAdmin)
            IconButton(
              onPressed: () => _confirmDeleteAll(context, controller, loc),
              icon: const Icon(Iconsax.trash, color: Colors.red),
              tooltip: loc.deleteAllAnonymousUsers,
            ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.users.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Iconsax.user_remove, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  loc.noAnonymousUsers,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  loc.allUsersAuthenticated,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Stats Header
            Container(
              margin: const EdgeInsets.all(AppSizes.defaultSpace),
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.user_tag, color: Colors.orange, size: 32),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          loc.anonymousUsersCount(controller.users.length),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          loc.anonymousUsersSubtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // User List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.defaultSpace,
                ),
                itemCount: controller.users.length,
                itemBuilder: (context, index) {
                  final user = controller.users[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSizes.sm),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.orange.withValues(alpha: 0.2),
                        backgroundImage: user.profilePicture.isNotEmpty
                            ? CachedNetworkImageProvider(user.profilePicture)
                            : null,
                        child: user.profilePicture.isEmpty
                            ? const Icon(Iconsax.user, color: Colors.orange)
                            : null,
                      ),
                      title: Text(
                        user.fullName.isEmpty ? loc.guestUser : user.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ID: ${user.id?.substring(0, 8)}...',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            loc.created(
                              DateFormat('dd MMM yyyy').format(DateTime.now()),
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            loc.lastSeen(
                              user.lastSeen != null
                                  ? DateFormat(
                                      'dd MMM yyyy',
                                    ).format(user.lastSeen!)
                                  : loc.never,
                            ),
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Iconsax.more),
                        onSelected: (value) {
                          if (value == 'delete') {
                            _deleteUser(context, controller, user, loc);
                          }
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(
                                  Iconsax.trash,
                                  color: Colors.red,
                                  size: 18,
                                ),
                                SizedBox(width: 8),
                                Text(txt.deleteUser),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      }),
    );
  }

  void _deleteUser(
    BuildContext context,
    AdminUserController controller,
    UserModel user,
    AppLocalizations loc,
  ) {
    Get.defaultDialog(
      title: txt.deleteUser,
      middleText: txt.deleteUserConfirm,
      textConfirm: txt.delete,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back();
        controller.deleteUser(user.id!);
      },
      onCancel: () => Get.back(),
    );
  }

  void _confirmDeleteAll(
    BuildContext context,
    AdminUserController controller,
    AppLocalizations loc,
  ) {
    Get.defaultDialog(
      title: loc.deleteAllAnonymousUsers,
      middleText: loc.deleteAllAnonymousUsersConfirm,
      textConfirm: loc.deleteAll,
      textCancel: loc.cancel,
      confirmTextColor: Colors.white,
      buttonColor: Colors.red,
      onConfirm: () {
        Get.back();
        controller.deleteAllAnonymousUsers();
      },
      onCancel: () => Get.back(),
    );
  }
}
