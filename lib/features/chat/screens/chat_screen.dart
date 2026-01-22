import 'package:dash_chat_2/dash_chat_2.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/features/chat/controllers/chat_controller.dart';
import 'package:reviews_app/features/chat/models/chat_model.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/common/widgets/effects/glowing_wrapper.dart';

class ChatScreen extends StatelessWidget {
  final String roomId;
  final UserModel targetUser;
  final String? highlightMessageId;

  const ChatScreen({
    super.key,
    required this.roomId,
    required this.targetUser,
    this.highlightMessageId,
  });

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);
    final controller = Get.isRegistered<ChatController>()
        ? Get.find<ChatController>()
        : Get.put(ChatController());

    final currentUser = UserController.instance.user.value;
    final isDark = AppHelperFunctions.isDarkMode(context);

    // Mark room as read when opened
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.markAsRead(roomId);
    });

    final ChatUser chatUser = ChatUser(
      id: currentUser.id!,
      firstName: currentUser.firstName,
      lastName: currentUser.lastName,
      profileImage: currentUser.profilePicture,
    );

    final ChatUser otherChatUser = ChatUser(
      id: targetUser.id!,
      firstName: targetUser.firstName,
      lastName: targetUser.lastName,
      profileImage: targetUser.profilePicture,
    );

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.softGrey,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: isDark ? AppColors.black : AppColors.white,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : Colors.black,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Hero(
              tag: 'avatar_${targetUser.id}',
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.primaryColor.withValues(alpha: 0.1),
                backgroundImage: targetUser.profilePicture.isNotEmpty
                    ? NetworkImage(targetUser.profilePicture)
                    : null,
                child: targetUser.profilePicture.isEmpty
                    ? const Icon(
                        Icons.person,
                        color: AppColors.primaryColor,
                        size: 20,
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    targetUser.fullName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  StreamBuilder<UserModel>(
                    stream: UserRepository.instance.getUserStream(
                      targetUser.id!,
                    ),
                    initialData: targetUser,
                    builder: (context, snapshot) {
                      final user = snapshot.data ?? targetUser;
                      final bool isOnline = user.isOnline;

                      return Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isOnline ? Colors.green : Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isOnline
                                ? txt.online
                                : (user.lastSeen != null
                                      ? '${txt.offline} • ${txt.formatChatTimestamp(user.lastSeen!)}'
                                      : txt.offline),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: isOnline ? Colors.green : Colors.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage(
              'assets/images/chat_bg.png',
            ), // Fallback or pattern
            opacity: isDark ? 0.05 : 0.03,
            repeat: ImageRepeat.repeat,
            onError: (_, __) {}, // Silently fail if image not found
          ),
        ),
        child: StreamBuilder<List<MessageModel>>(
          stream: controller.chatRepository.getMessages(roomId),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              );
            }

            final messages = snapshot.data!;
            final chatMessages = messages.map((m) {
              return ChatMessage(
                user: m.senderId == currentUser.id ? chatUser : otherChatUser,
                text: m.text,
                createdAt: m.createdAt,
                customProperties: {'id': m.id},
              );
            }).toList();

            return DashChat(
              currentUser: chatUser,
              onSend: (ChatMessage m) {
                controller.sendMessage(roomId, m.text, targetUser.id!);
              },
              messages: chatMessages,
              inputOptions: InputOptions(
                alwaysShowSend: false,
                cursorStyle: const CursorStyle(color: AppColors.primaryColor),
                inputDecoration: InputDecoration(
                  hintText: txt.typeAMessage,
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 15),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: isDark ? AppColors.darkerGrey : AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                inputMaxLines: 5,
                sendButtonBuilder: (onSend) {
                  return Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.primaryColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primaryColor,
                            blurRadius: 8,
                            offset: Offset(0, 2),
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: onSend,
                        icon: const Icon(
                          Iconsax.send_1,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  );
                },
              ),
              messageOptions: MessageOptions(
                showOtherUsersAvatar: false,
                showTime: true,
                currentUserContainerColor: AppColors.primaryColor,
                currentUserTextColor: Colors.white,
                containerColor: isDark ? AppColors.darkerGrey : AppColors.white,
                textColor: isDark ? Colors.white : Colors.black87,
                timeFontSize: 10,
                messagePadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                borderRadius: 22,
                messageTextBuilder: (message, previous, next) {
                  final isCurrentUser = message.user.id == currentUser.id;
                  final isHighlighted =
                      highlightMessageId != null &&
                      message.customProperties != null &&
                      message.customProperties!['id'] == highlightMessageId;

                  final textColor = isCurrentUser
                      ? Colors.white
                      : (isDark ? Colors.white : Colors.black87);

                  return GlowingWrapper(
                    isHighlighted: isHighlighted,
                    child: Text(
                      message.text,
                      style: TextStyle(color: textColor),
                    ),
                  );
                },
              ),
              messageListOptions: MessageListOptions(
                showDateSeparator: true,
                dateSeparatorFormat: DateFormat.yMMMMd(),
                dateSeparatorBuilder: (date) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white10 : Colors.black12,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        DateFormat.yMMMd().format(date),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white54 : Colors.black54,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
