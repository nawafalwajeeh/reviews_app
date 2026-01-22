import 'package:cloud_firestore/cloud_firestore.dart';

class ReportModel {
  final String id;
  final String reporterId;
  final String reportedContentId;
  final String type; // 'place', 'review', 'post', 'user'
  final String reason;
  final String description;
  final DateTime timestamp;
  final String status; // 'pending', 'reviewed', 'resolved'

  ReportModel({
    required this.id,
    required this.reporterId,
    required this.reportedContentId,
    required this.type,
    required this.reason,
    this.description = '',
    required this.timestamp,
    this.status = 'pending',
  });

  Map<String, dynamic> toJson() {
    return {
      'Id': id,
      'ReporterId': reporterId,
      'ReportedContentId': reportedContentId,
      'Type': type,
      'Reason': reason,
      'Description': description,
      'Timestamp': Timestamp.fromDate(timestamp),
      'Status': status,
    };
  }

  factory ReportModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    if (document.data() == null) return ReportModel.empty();
    final data = document.data()!;
    return ReportModel(
      id: document.id,
      reporterId: data['ReporterId'] ?? '',
      reportedContentId: data['ReportedContentId'] ?? '',
      type: data['Type'] ?? '',
      reason: data['Reason'] ?? '',
      description: data['Description'] ?? '',
      timestamp: (data['Timestamp'] as Timestamp).toDate(),
      status: data['Status'] ?? 'pending',
    );
  }

  static ReportModel empty() => ReportModel(
    id: '',
    reporterId: '',
    reportedContentId: '',
    type: '',
    reason: '',
    timestamp: DateTime.now(),
  );
}
