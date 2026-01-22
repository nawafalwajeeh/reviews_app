import 'package:flutter/material.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/review/controllers/comment_controller.dart';

class BottomCommentInputField extends StatelessWidget {
  const BottomCommentInputField({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final appLocalizations = AppLocalizations.of(context);
    final controller = CommentController.instance;

    return Container(
      decoration: BoxDecoration(
        color: dark ? AppColors.dark : AppColors.white,
        border: Border(
          top: BorderSide(
            color: AppColors.grey.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
      ),
      padding: const EdgeInsets.only(
        top: AppSizes.sm,
        bottom: AppSizes.sm,
        left: AppSizes.defaultSpace,
        right: AppSizes.defaultSpace,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Input Field Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              /// -- Current User Avatar
              if (Get.isRegistered<UserController>())
                Obx(() {
                  final user = UserController.instance.user.value;
                  return Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primaryColor.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryColor,
                      backgroundImage: user.profilePicture.isNotEmpty
                          ? CachedNetworkImageProvider(user.profilePicture)
                          : null,
                      child: user.profilePicture.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 20,
                              color: Colors.white,
                            )
                          : null,
                    ),
                  );
                }),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: dark ? AppColors.darkerGrey : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Obx(
                    () => TextField(
                      controller: controller.commentController,
                      maxLines: 4,
                      minLines: 1,
                      style: const TextStyle(fontSize: 14),
                      decoration: InputDecoration(
                        prefixIcon:
                            (controller.isEditing.value ||
                                controller.isReplying.value)
                            ? Padding(
                                padding: const EdgeInsets.only(
                                  left: 12,
                                  right: 8,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      controller.isEditing.value
                                          ? 'Editing...'
                                          : 'Replying...',
                                      style: const TextStyle(
                                        color: AppColors.primaryColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    GestureDetector(
                                      onTap: () => controller.isEditing.value
                                          ? controller.cancelEdit()
                                          : controller.cancelReply(),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: AppColors.primaryColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      width: 1,
                                      height: 16,
                                      color: AppColors.grey.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : null,
                        hintText: controller.isReplying.value
                            ? '${appLocalizations.replyingTo} ${controller.replyingToUserName.value}'
                            : appLocalizations.addNewComment,
                        border: InputBorder.none,
                        hintStyle: TextStyle(
                          fontSize: 14,
                          color: dark ? Colors.grey[500] : Colors.grey[600],
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Obx(
                () => Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryColor, AppColors.secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: controller.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            controller.isEditing.value
                                ? Icons.check_rounded
                                : Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                    onPressed: () {
                      final text = controller.commentController.text.trim();
                      if (text.isEmpty || controller.isLoading) return;

                      if (controller.isEditing.value) {
                        controller
                            .updateComment(
                              controller.editingCommentId.value,
                              text,
                            )
                            .then((_) {
                              controller.cancelEdit();
                            });
                      } else if (controller.isReplying.value) {
                        controller
                            .addComment(
                              text,
                              parentCommentId:
                                  controller.replyingToCommentId.value,
                            )
                            .then((success) {
                              if (success == true) {
                                controller.cancelReply();
                                controller.commentController.clear();
                              }
                            });
                      } else {
                        controller.addComment(text).then((success) {
                          if (success == true) {
                            controller.commentController.clear();
                          }
                        });
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
