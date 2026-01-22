import 'package:cloud_firestore/cloud_firestore.dart';

enum ActivityLogType {
  system, // Settings, Versioning, Maintenance
  user, // Banning, Role Changes, Permissions, Login
  content, // Creating/Deleting/Hiding Posts or Places
  admin, // Direct Admin operations
  engagement, // Likes, Follows, Comments (High-level)
  category, // Category management
}

class ActivityLogModel {
  final String? id;
  final String userId; // Actor ID
  final String userName; // Actor Name
  final String userAvatar; // Actor Avatar
  final String userRole; // Actor Role (admin, superAdmin, user)
  final String type; // ActivityLogType as String for FireStore
  final String description; // Human-readable description
  final String? targetId; // Optional: ID of the modified user/place/post
  final String? targetType; // Optional: 'User', 'Place', 'Post'
  final Map<String, dynamic>?
  metadata; // Extra context (e.g., {'oldLimit': 5, 'newLimit': 10})
  final DateTime timestamp;

  ActivityLogModel({
    this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.userRole,
    required this.type,
    required this.description,
    this.targetId,
    this.targetType,
    this.metadata,
    required this.timestamp,
  });

  /// Convert to JSON for Firestore
  Map<String, dynamic> toJson() => {
    'UserId': userId,
    'UserName': userName,
    'UserAvatar': userAvatar,
    'UserRole': userRole,
    'Type': type,
    'Description': description,
    'TargetId': targetId,
    'TargetType': targetType,
    'Metadata': metadata,
    'Timestamp': FieldValue.serverTimestamp(), // Firestore Server Timestamp
  };

  /// Factory for creating from Firestore Snapshot
  factory ActivityLogModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    if (document.data() != null) {
      final data = document.data()!;
      return ActivityLogModel(
        id: document.id,
        userId: data['UserId'] ?? '',
        userName: data['UserName'] ?? '',
        userAvatar: data['UserAvatar'] ?? '',
        userRole: data['UserRole'] ?? '',
        type: data['Type'] ?? 'user',
        description: data['Description'] ?? '',
        targetId: data['TargetId'],
        targetType: data['TargetType'],
        metadata: data['Metadata'],
        timestamp:
            (data['Timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    } else {
      return ActivityLogModel.empty();
    }
  }

  static ActivityLogModel empty() => ActivityLogModel(
    userId: '',
    userName: '',
    userAvatar: '',
    userRole: '',
    type: 'system',
    description: '',
    timestamp: DateTime.now(),
  );
}
