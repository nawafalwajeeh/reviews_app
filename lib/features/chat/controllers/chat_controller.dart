import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/data/repositories/chat/chat_repository.dart';
import 'package:reviews_app/features/chat/models/chat_model.dart';
import 'package:reviews_app/features/chat/screens/chat_screen.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/features/review/models/place_model.dart';

class ChatController extends GetxController {
  static ChatController get instance => Get.find();

  final chatRepository = Get.put(ChatRepository());
  final userController = UserController.instance;

  RxList<ChatRoomModel> chatRooms = <ChatRoomModel>[].obs;

  int get totalUnreadCount {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    return chatRooms.fold(
      0,
      (sum, room) => sum + (room.unreadCounts[currentUserId] ?? 0),
    );
  }

  @override
  void onInit() {
    super.onInit();
    chatRooms.bindStream(chatRepository.getChatRooms());
  }

  /// Start chat with a place creator
  Future<void> startChatWithPlaceCreator(PlaceModel place) async {
    if (place.userId == AuthenticationRepository.instance.getUserID) {
      Get.snackbar('Error', 'You cannot chat with yourself');
      return;
    }

    // Create/Get room
    final roomId = await chatRepository.createChatRoom(place.userId);

    // Navigate to chat screen
    // We need the target user's details for the header.
    // Ideally we pass a User object.
    // For now, we'll create a minimal User object from PlaceModel data if available, or fetch it.

    final targetUser = UserModel(
      id: place.userId,
      firstName: place.creatorName.split(' ').first,
      lastName: place.creatorName.split(' ').length > 1
          ? place.creatorName.split(' ').sublist(1).join(' ')
          : '',
      userName: '',
      email: '',
      phoneNumber: '',
      profilePicture: place.creatorAvatarUrl,
    );

    Get.to(() => ChatScreen(roomId: roomId, targetUser: targetUser));
  }

  /// Send Message
  Future<void> sendMessage(
    String roomId,
    String text,
    String recipientId,
  ) async {
    if (text.trim().isEmpty) return;

    final message = MessageModel(
      id: '',
      senderId: AuthenticationRepository.instance.getUserID,
      text: text,
      createdAt: DateTime.now(),
    );

    await chatRepository.sendMessage(roomId, message, recipientId);

    // Trigger notification
    _sendChatNotification(recipientId, text, roomId);
  }

  /// Mark room as read
  Future<void> markAsRead(String roomId) async {
    await chatRepository.markRoomAsRead(roomId);
  }

  /// Send chat notification (Helper)
  Future<void> _sendChatNotification(
    String recipientId,
    String text,
    String roomId,
  ) async {
    try {
      final notificationController = NotificationController.instance;
      await notificationController.sendNewMessageNotification(
        recipientId: recipientId,
        text: text,
        roomId: roomId,
      );
    } catch (e) {
      print('Error sending chat notification: $e');
    }
  }
}
