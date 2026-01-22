// place_interaction_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class PlaceInteraction {
  final String userId;
  final String userName;
  final String userAvatar;
  final DateTime timestamp;
  final String formattedTime;
  final String type; // 'like' or 'view'

  PlaceInteraction({
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.timestamp,
    required this.formattedTime,
    required this.type,
  });

  // Add fromJson method
  factory PlaceInteraction.fromJson(Map<String, dynamic> json) {
    return PlaceInteraction(
      userId: json['userId'] ?? '',
      userName: json['userName'] ?? 'Unknown User',
      userAvatar: json['userAvatar'] ?? '',
      timestamp: (json['timestamp'] as Timestamp).toDate(),
      formattedTime: json['formattedTime'] ?? '',
      type: json['type'] ?? 'unknown',
    );
  }

  // Add toJson method
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'userName': userName,
      'userAvatar': userAvatar,
      'timestamp': Timestamp.fromDate(timestamp),
      'formattedTime': formattedTime,
      'type': type,
    };
  }
}