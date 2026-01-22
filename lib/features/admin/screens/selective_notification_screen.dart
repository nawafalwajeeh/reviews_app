import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/popups/loaders.dart';

import 'package:reviews_app/features/review/controllers/notification_controller.dart';

class SelectiveNotificationScreen extends StatefulWidget {
  const SelectiveNotificationScreen({super.key});

  @override
  State<SelectiveNotificationScreen> createState() =>
      _SelectiveNotificationScreenState();
}

class _SelectiveNotificationScreenState
    extends State<SelectiveNotificationScreen> {
  final titleController = TextEditingController();
  final messageController = TextEditingController();
  final searchController = TextEditingController();

  final selectedUsers = <String>{}.obs;
  final allUsers = <UserModel>[].obs;
  final filteredUsers = <UserModel>[].obs;
  final isLoading = false.obs;
  final isSending = false.obs;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    try {
      isLoading.value = true;
      final snapshot = await FirebaseFirestore.instance
          .collection('Users')
          .where('Email', isNotEqualTo: '')
          .orderBy('Email')
          .orderBy('Username')
          .limit(100)
          .get();

      allUsers.value = snapshot.docs
          .map((doc) => UserModel.fromSnapshot(doc))
          .where((u) => u.email.isNotEmpty && !u.email.contains('guest'))
          .toList();

      filteredUsers.value = allUsers;
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void _searchUsers(String query) {
    if (query.isEmpty) {
      filteredUsers.value = allUsers;
    } else {
      filteredUsers.value = allUsers
          .where(
            (user) =>
                user.fullName.toLowerCase().contains(query.toLowerCase()) ||
                user.email.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
  }

  Future<void> _sendNotifications() async {
    if (selectedUsers.isEmpty) {
      AppLoaders.warningSnackBar(
        title: txt.noUsersSelected,
        message: txt.pleaseSelectAtLeastOneUser,
      );
      return;
    }

    if (titleController.text.trim().isEmpty ||
        messageController.text.trim().isEmpty) {
      AppLoaders.warningSnackBar(
        title: txt.missingInformation,
        message: txt.pleaseEnterTitleAndMessage,
      );
      return;
    }

    try {
      isSending.value = true;
      final notificationController = Get.put(NotificationController());

      // Use Future.wait to send notifications in parallel
      final sendTasks = selectedUsers.map((userId) {
        return notificationController.sendNotification(
          toUserId: userId,
          type:
              'admin_notification', // Changed from 'admin' for better server handling
          title: titleController.text.trim(),
          body: messageController.text.trim(),
          extraData: {
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            'adminSource': 'selective_screen',
          },
        );
      }).toList();

      final results = await Future.wait(sendTasks);
      final successCount = results.where((success) => success).length;

      if (successCount > 0) {
        AppLoaders.successSnackBar(
          title: txt.success,
          message: txt.notificationsSent(successCount),
        );

        // Clear form
        titleController.clear();
        messageController.clear();
        selectedUsers.clear();
      } else {
        AppLoaders.errorSnackBar(
          title: txt.error,
          message: txt.failedToSendNotifications,
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      isSending.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(loc.selectiveNotifications),
        actions: [
          Obx(
            () => selectedUsers.isNotEmpty
                ? TextButton(
                    onPressed: () => selectedUsers.clear(),
                    child: Text(loc.clearAll),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(AppSizes.defaultSpace),
            child: TextField(
              controller: searchController,
              onChanged: _searchUsers,
              decoration: InputDecoration(
                hintText: loc.searchUsers,
                prefixIcon: const Icon(Iconsax.search_normal),
                suffixIcon: searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          _searchUsers('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Selected Count & Select All
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.defaultSpace,
            ),
            child: Row(
              children: [
                Obx(
                  () => Text(
                    loc.selectedCount(selectedUsers.length),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Obx(() {
                  final allSelected =
                      filteredUsers.isNotEmpty &&
                      filteredUsers.every((u) => selectedUsers.contains(u.id));
                  return TextButton.icon(
                    onPressed: () {
                      if (allSelected) {
                        for (var user in filteredUsers) {
                          selectedUsers.remove(user.id);
                        }
                      } else {
                        for (var user in filteredUsers) {
                          selectedUsers.add(user.id!);
                        }
                      }
                    },
                    icon: Icon(
                      allSelected ? Iconsax.minus_square : Iconsax.tick_square,
                    ),
                    label: Text(allSelected ? loc.deselectAll : loc.selectAll),
                  );
                }),
              ],
            ),
          ),

          const Divider(),

          // User List
          Expanded(
            child: Obx(() {
              if (isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (filteredUsers.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Iconsax.user_remove,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        loc.noUsersFound,
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.defaultSpace,
                  vertical: AppSizes.sm,
                ),
                itemCount: filteredUsers.length,
                itemBuilder: (context, index) {
                  final user = filteredUsers[index];
                  // Optimized selection - Avoid rebuilding entire list per click
                  return Obx(() {
                    final isSelected = selectedUsers.contains(user.id);
                    return Card(
                      elevation: 0,
                      color: isSelected
                          ? AppColors.primaryColor.withValues(alpha: 0.05)
                          : (dark ? AppColors.darkContainer : Colors.grey[50]),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primaryColor
                              : Colors.transparent,
                        ),
                      ),
                      margin: const EdgeInsets.only(bottom: AppSizes.sm),
                      child: CheckboxListTile(
                        value: isSelected,
                        onChanged: (value) {
                          if (value == true) {
                            selectedUsers.add(user.id!);
                          } else {
                            selectedUsers.remove(user.id);
                          }
                        },
                        secondary: CircleAvatar(
                          radius: 20,
                          backgroundColor: Colors.grey[300],
                          backgroundImage: user.profilePicture.isNotEmpty
                              ? CachedNetworkImageProvider(user.profilePicture)
                              : null,
                          child: user.profilePicture.isEmpty
                              ? const Icon(Iconsax.user, size: 20)
                              : null,
                        ),
                        title: Text(
                          user.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          user.email,
                          style: const TextStyle(fontSize: 12),
                        ),
                        activeColor: AppColors.primaryColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.md,
                          vertical: 0,
                        ),
                      ),
                    );
                  });
                },
              );
            }),
          ),

          // Notification Form (Dynamic Visibility & Optimized Space)
          Obx(() {
            final isVisible = selectedUsers.isNotEmpty;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              height: isVisible ? null : 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: isVisible ? 1 : 0,
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Container(
                    padding: const EdgeInsets.all(AppSizes.defaultSpace),
                    decoration: BoxDecoration(
                      color: dark ? AppColors.dark : Colors.white,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Iconsax.notification_status,
                              color: AppColors.primaryColor,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              loc.composeNotification,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),
                        TextField(
                          controller: titleController,
                          decoration: InputDecoration(
                            labelText: loc.title,
                            prefixIcon: Icon(Iconsax.message_text, size: 20),
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        TextField(
                          controller: messageController,
                          maxLines: 2,
                          decoration: InputDecoration(
                            labelText: loc.message,
                            prefixIcon: Icon(Iconsax.document_text, size: 20),
                            contentPadding: EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                        const SizedBox(height: AppSizes.md),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: isSending.value
                                ? null
                                : _sendNotifications,
                            icon: isSending.value
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Iconsax.send_1, size: 18),
                            label: Text(
                              isSending.value
                                  ? loc.sending
                                  : loc.sendToUsersCount(selectedUsers.length),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    messageController.dispose();
    searchController.dispose();
    super.dispose();
  }
}
