import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/images/circular_image.dart';
import 'package:reviews_app/features/admin/controllers/admin_user_controller.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/formatters/formatter.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/features/chat/screens/chat_screen.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/utils/popups/loaders.dart';

class AdminUserCard extends StatelessWidget {
  const AdminUserCard({super.key, required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final controller = AdminUserController.instance;
    final loc = AppLocalizations.of(context);
    final dark = AppHelperFunctions.isDarkMode(context);
    final currentUser = UserController.instance.user.value;
    final isSuperAdmin = currentUser.role == 'superAdmin';

    return Container(
      constraints: const BoxConstraints(minHeight: 125),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.xs),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkContainer : AppColors.softGrey,
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
        border: user.isBanned ? Border.all(color: Colors.red) : null,
      ),
      child: Center(
        child: ListTile(
          onTap: () => Get.to(() => CreatorDetailsScreen(creator: user)),
          leading: AppCircularImage(
            image: user.profilePicture,
            width: 50,
            height: 50,
            isNetworkImage: true,
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.fullName,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (user.isOnline)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.email,
                style: Theme.of(context).textTheme.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (!user.isOnline && user.lastSeen != null)
                Text(
                  loc.lastSeen(AppFormatter.formatDate(user.lastSeen)),
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.apply(color: Colors.grey),
                ),
              const SizedBox(height: 8),
              _buildRoleBadge(user),
              if (user.isBanned)
                Text(
                  loc.banned,
                  style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              if (!user.canCreateContent)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    loc.creationDisabled,
                    style: TextStyle(
                      color: Colors.red.shade800,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Iconsax.message, color: Colors.blue),
                onPressed: () {
                  final roomId = controller.getChatRoomId(
                    currentUser.id!,
                    user.id!,
                  );
                  Get.to(() => ChatScreen(targetUser: user, roomId: roomId));
                },
              ),
              PopupMenuButton<String>(
                icon: const Icon(Iconsax.more),
                onSelected: (value) {
                  if (value == 'ban') {
                    Get.defaultDialog(
                      title: user.isBanned ? loc.unbanUser : loc.banUser,
                      middleText: loc.reallyBanUser,
                      confirmTextColor: Colors.white,
                      onConfirm: () {
                        controller.toggleBan(user);
                        Get.back();
                      },
                    );
                  } else if (value == 'role') {
                    if (isSuperAdmin) {
                      _showRoleSelectionDialog(context, controller, user);
                    } else {
                      AppLoaders.warningSnackBar(
                        title: loc.restricted,
                        message: loc.superAdminRoleChangeOnly,
                      );
                    }
                  } else if (value == 'notify') {
                    _showNotificationDialog(context, controller, user);
                  } else if (value == 'creator') {
                    controller.toggleCreatorStatus(user);
                  } else if (value == 'top_creator') {
                    controller.toggleTopCreatorStatus(user);
                  } else if (value == 'restrict_creation') {
                    controller.toggleContentCreationStatus(user);
                  }
                },
                itemBuilder: (context) {
                  final items = <PopupMenuEntry<String>>[];

                  // RBAC: Only allow banning if currentUser is SuperAdmin OR target is a regular User
                  // (Admins cannot ban other Admins or SuperAdmins)
                  final canBan =
                      isSuperAdmin ||
                      (user.role != 'admin' && user.role != 'superAdmin');

                  if (canBan) {
                    items.add(
                      PopupMenuItem(
                        value: 'ban',
                        child: Text(
                          user.isBanned ? loc.unbanUser : loc.banUser,
                        ),
                      ),
                    );
                  }

                  items.add(
                    PopupMenuItem(
                      value: 'notify',
                      child: Text(loc.sendCustomNotification),
                    ),
                  );

                  if (isSuperAdmin) {
                    items.insert(
                      1,
                      PopupMenuItem(value: 'role', child: Text(loc.changeRole)),
                    );
                    items.add(const PopupMenuDivider());
                    items.add(
                      PopupMenuItem(
                        value: 'creator',
                        child: Text(
                          user.hasCreatedPlaces
                              ? loc.revokeCreator
                              : loc.makeCreator,
                        ),
                      ),
                    );
                    items.add(
                      PopupMenuItem(
                        value: 'top_creator',
                        child: Text(
                          user.isTopCreator
                              ? loc.demoteFromTop
                              : loc.promoteToTop,
                        ),
                      ),
                    );
                    items.add(
                      PopupMenuItem(
                        value: 'restrict_creation',
                        child: Text(
                          user.canCreateContent
                              ? loc.disableCreation
                              : loc.enableCreation,
                        ),
                      ),
                    );
                  }
                  return items;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleBadge(UserModel user) {
    final role = user.role;
    Color color;
    String text;
    final loc = AppLocalizations.of(Get.context!); // Access loc here

    switch (role) {
      case 'superAdmin':
        color = Colors.purple;
        text = loc.superAdmin;
        break;
      case 'admin':
        color = Colors.orange;
        text = loc.admin;
        break;
      default:
        color = Colors.grey;
        text = loc.user;
        break;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        if (user.hasCreatedPlaces) ...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.blue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.blue.withValues(alpha: 0.5)),
            ),
            child: Text(
              loc.creator.toUpperCase(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
        ],
        if (user.isTopCreator) ...[
          const SizedBox(width: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star, size: 10, color: Colors.amber),
                const SizedBox(width: 2),
                Text(
                  loc.top,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _showRoleSelectionDialog(
    BuildContext context,
    AdminUserController controller,
    UserModel user,
  ) {
    Get.defaultDialog(
      title: txt.updateUserRole,
      content: Column(
        children: [
          ListTile(
            title: Text(txt.user),
            onTap: () {
              controller.updateRole(user, 'user');
              Get.back();
            },
          ),
          ListTile(
            title: Text(txt.admin),
            onTap: () {
              controller.updateRole(user, 'admin');
              Get.back();
            },
          ),
          ListTile(
            title: Text(txt.superAdmin),
            onTap: () {
              controller.updateRole(user, 'superAdmin');
              Get.back();
            },
          ),
        ],
      ),
    );
  }

  void _showNotificationDialog(
    BuildContext context,
    AdminUserController controller,
    UserModel user,
  ) {
    final textController = TextEditingController();
    Get.defaultDialog(
      title: txt.sendCustomNotification,
      content: TextField(
        controller: textController,
        decoration: InputDecoration(hintText: txt.writeMessage),
      ),
      confirm: ElevatedButton(
        onPressed: () {
          controller.sendCustomNotification(user, textController.text);
          Get.back();
        },
        child: Text(txt.send),
      ),
    );
  }
}
