import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/chat/controllers/chat_controller.dart';
import 'package:reviews_app/features/chat/models/chat_model.dart';
import 'package:reviews_app/features/chat/screens/chat_screen.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

import '../../../common/widgets/icons/circular_icon.dart';
import '../../../data/services/localization/localization_service.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final controller = Get.put(ChatController());
  final TextEditingController _searchController = TextEditingController();
  final RxString searchQuery = ''.obs;
  final RxList<ChatRoomModel> filteredChats = <ChatRoomModel>[].obs;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      searchQuery.value = _searchController.text;
      _filterChats(searchQuery.value, Get.find<ChatController>().chatRooms);
    });
    // Initialize filteredChats with all chats if search is empty
    ever(Get.find<ChatController>().chatRooms, (List<ChatRoomModel> allChats) {
      if (searchQuery.isEmpty) {
        filteredChats.assignAll(allChats);
      } else {
        _filterChats(searchQuery.value, allChats);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterChats(String query, List<ChatRoomModel> allChats) {
    if (query.isEmpty) {
      filteredChats.assignAll(allChats); // Show all chats if search is empty
      return;
    }

    final filtered = allChats.where((room) {
      // Check against last message content
      return room.lastMessage.toLowerCase().contains(query.toLowerCase());
    }).toList();

    filteredChats.assignAll(filtered);
  }

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);
    final controller = Get.isRegistered<ChatController>()
        ? Get.find<ChatController>()
        : Get.put(ChatController());
    final creatorsController = Get.isRegistered<CreatorsController>()
        ? Get.find<CreatorsController>()
        : Get.put(CreatorsController());
    final currentUserId = AuthenticationRepository.instance.getUserID;
    final isDark = AppHelperFunctions.isDarkMode(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.black : AppColors.softGrey,
      body: CustomScrollView(
        slivers: [
          // Premium Sliver AppBar
          SliverAppBar(
            expandedHeight: 100.0,
            floating: false,
            pinned: true,
            elevation: 0,
            title: Text(txt.myChats),
            backgroundColor: isDark ? AppColors.black : AppColors.white,
            // flexibleSpace: FlexibleSpaceBar(
            // title: Text(
            //   txt.myChats,
            // style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            //   fontWeight: FontWeight.bold,
            //   color: isDark ? AppColors.white : AppColors.black,
            // ),
            // ),
            // centerTitle: false,
            // titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
            // titlePadding: const EdgeInsets.only(
            //   top: 0,
            //   right: 20,
            // left: 20,
            // bottom: 16,
            // ),
            leading: AppCircularIcon(
              icon: LocalizationService.instance.isRTL()
                  ? Iconsax.arrow_right
                  : Iconsax.arrow_left,
              color: AppHelperFunctions.isDarkMode(context)
                  ? AppColors.white
                  : AppColors.dark,
              onPressed: () => Get.back(),
            ),
          ),
          // CustomAppBar(title: Text(txt.myChats), showBackArrow: true),

          // Functional Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: txt.searchChats,
                  hintStyle: const TextStyle(color: Colors.grey),
                  prefixIcon: const Icon(
                    Iconsax.search_normal,
                    color: Colors.grey,
                    size: 20,
                  ),
                  suffixIcon: Obx(
                    () => searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              searchQuery.value = '';
                            },
                          )
                        : const SizedBox.shrink(),
                  ),
                  filled: true,
                  fillColor: isDark ? AppColors.darkerGrey : AppColors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
              ),
            ),
          ),

          // Suggested Creators Section
          Obx(() {
            if (creatorsController.topCreators.isEmpty) {
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            }

            return SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.defaultSpace,
                    ),
                    child: Text(
                      txt.suggestedCreators,
                      // 'Suggested Creators',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.white : AppColors.black,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.defaultSpace,
                      ),
                      itemCount: creatorsController.topCreators.take(10).length,
                      itemBuilder: (context, index) {
                        final creator = creatorsController.topCreators[index];
                        return _buildCreatorChip(
                          context,
                          creator,
                          isDark,
                          creatorsController,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          }),

          // Chat List
          Obx(() {
            if (controller.chatRooms.isEmpty) {
              return SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Iconsax.message_notif,
                          size: 60,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        txt.noConversationsYet,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: Text(
                          txt.startChatting,
                          textAlign: TextAlign.center,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                final room = controller.chatRooms[index];
                final otherUserId = room.participants.firstWhere(
                  (id) => id != currentUserId,
                  orElse: () => '',
                );

                if (otherUserId.isEmpty) return const SizedBox.shrink();

                return FutureBuilder<UserModel>(
                  future: UserRepository.instance.fetchUserById(otherUserId),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return _buildShimmerTile(isDark);
                    }

                    final user = snapshot.data!;
                    final unreadCount = room.unreadCounts[currentUserId] ?? 0;
                    

                    return _buildChatTile(
                      context,
                      room,
                      user,
                      unreadCount,
                      isDark,
                      txt,
                    );
                  },
                );
              }, childCount: controller.chatRooms.length),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildChatTile(
    BuildContext context,
    dynamic room,
    UserModel user,
    int unreadCount,
    bool isDark,
    AppLocalizations txt,
  ) {
    return InkWell(
      onTap: () => Get.to(() => ChatScreen(roomId: room.id, targetUser: user)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkerGrey.withValues(alpha: 0.5)
              : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            if (!isDark)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Row(
          children: [
            Hero(
              tag: 'avatar_${user.id}',
              child: Stack(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: unreadCount > 0
                            ? AppColors.primaryColor
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primaryColor.withValues(
                        alpha: 0.1,
                      ),
                      backgroundImage: user.profilePicture.isNotEmpty
                          ? NetworkImage(user.profilePicture)
                          : null,
                      child: user.profilePicture.isEmpty
                          ? const Icon(
                              Icons.person,
                              color: AppColors.primaryColor,
                              size: 30,
                            )
                          : null,
                    ),
                  ),
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.darkerGrey : Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        user.fullName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontWeight: unreadCount > 0
                                  ? FontWeight.bold
                                  : FontWeight.w600,
                            ),
                      ),
                      Text(
                        _formatTime(room.lastMessageTime),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: unreadCount > 0
                              ? AppColors.primaryColor
                              : Colors.grey,
                          fontWeight: unreadCount > 0
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          room.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: unreadCount > 0
                                    ? (isDark ? Colors.white : Colors.black)
                                    : Colors.grey,
                                fontWeight: unreadCount > 0
                                    ? FontWeight.w500
                                    : FontWeight.normal,
                              ),
                        ),
                      ),
                      if (unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            unreadCount.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerTile(bool isDark) {
    return ListTile(
      leading: CircleAvatar(
        radius: 30,
        backgroundColor: isDark
            ? Colors.white10
            : Colors.black.withValues(alpha: 0.05),
      ),
      title: Container(
        height: 15,
        width: 100,
        color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
      ),
      subtitle: Container(
        height: 12,
        width: 150,
        margin: const EdgeInsets.only(top: 8),
        color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    if (time.day == now.day &&
        time.month == now.month &&
        time.year == now.year) {
      return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (time.day == yesterday.day &&
        time.month == yesterday.month &&
        time.year == yesterday.year) {
      return 'Yesterday';
    }
    return '${time.day}/${time.month}/${time.year.toString().substring(2)}';
  }

  Widget _buildCreatorChip(
    BuildContext context,
    UserModel creator,
    bool isDark,
    CreatorsController creatorsController,
  ) {
    return GestureDetector(
      onTap: () {
        Get.to(() => CreatorDetailsScreen(creator: creator));
      },

      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          children: [
            Stack(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: ClipOval(
                    child: creator.profilePicture.isNotEmpty
                        ? Image.network(
                            creator.profilePicture,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: isDark
                                    ? Colors.grey.shade800
                                    : Colors.grey.shade200,
                                child: Icon(
                                  Icons.person,
                                  size: 30,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                            child: Icon(
                              Icons.person,
                              size: 30,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 18,
                    height: 18,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDark ? AppColors.black : AppColors.white,
                        width: 2,
                      ),
                    ),
                    child: const Icon(Icons.add, size: 12, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              creator.fullName.split(' ').first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
