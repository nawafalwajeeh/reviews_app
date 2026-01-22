import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/chat/models/chat_model.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';

class ChatRepository extends GetxController {
  static ChatRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Get stream of chat rooms for current user
  Stream<List<ChatRoomModel>> getChatRooms() {
    final userId = AuthenticationRepository.instance.getUserID;
    return _db
        .collection('ChatRooms')
        .where('participants', arrayContains: userId)
        .orderBy('lastMessageTime', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatRoomModel.fromSnapshot(doc))
              .toList(),
        );
  }

  /// Get stream of messages for a chat room
  Stream<List<MessageModel>> getMessages(String roomId) {
    return _db
        .collection('ChatRooms')
        .doc(roomId)
        .collection('Messages')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MessageModel.fromSnapshot(doc))
              .toList(),
        );
  }

  /// Create a new chat room or get existing one
  Future<String> createChatRoom(String targetUserId) async {
    final currentUserId = AuthenticationRepository.instance.getUserID;

    // Check if room already exists
    // Note: This is efficient for small number of rooms, but for scalability we might need a better structure.
    // For now, querying rooms where array contains currentUserId and checking if it also contains targetUserId logic client side or complex query?
    // Firestore limitation: cannot query array contains "X AND Y".
    // Alternative: Store roomId as "user1_user2" (sorted)

    final sortedIds = [currentUserId, targetUserId]..sort();
    final roomId = sortedIds.join('_');

    final doc = await _db.collection('ChatRooms').doc(roomId).get();
    if (!doc.exists) {
      final chatRoom = ChatRoomModel(
        id: roomId,
        participants: sortedIds,
        lastMessage: '',
        lastMessageTime: DateTime.now(),
        unreadCounts: {currentUserId: 0, targetUserId: 0},
      );
      await _db.collection('ChatRooms').doc(roomId).set(chatRoom.toJson());
    }
    return roomId;
  }

  /// Send a message
  Future<void> sendMessage(
    String roomId,
    MessageModel message,
    String recipientId,
  ) async {
    await _db
        .collection('ChatRooms')
        .doc(roomId)
        .collection('Messages')
        .add(message.toJson());

    // Update last message in chat room and increment unread count for recipient
    await _db.collection('ChatRooms').doc(roomId).update({
      'lastMessage': message.text,
      'lastMessageTime': Timestamp.fromDate(message.createdAt),
      'unreadCounts.$recipientId': FieldValue.increment(1),
    });
  }

  /// Mark all messages in a room as read for the current user
  Future<void> markRoomAsRead(String roomId) async {
    final currentUserId = AuthenticationRepository.instance.getUserID;
    await _db.collection('ChatRooms').doc(roomId).update({
      'unreadCounts.$currentUserId': 0,
    });
  }
}
