import 'package:cloud_firestore/cloud_firestore.dart';

class SystemSettingsModel {
  final bool allowAnonymousLogin;
  final bool maintenanceMode;
  final String minAppVersion;
  final bool globalContentCreationEnabled;
  final int maxPlaceImages;
  final int maxPlaceVideos;
  final int maxPostImages;
  final int maxPostVideos;
  final DateTime updatedAt;
  final String updatedBy;

  SystemSettingsModel({
    required this.allowAnonymousLogin,
    this.maintenanceMode = false,
    this.globalContentCreationEnabled = true,
    this.maxPlaceImages = 15,
    this.maxPlaceVideos = 5,
    this.maxPostImages = 10,
    this.maxPostVideos = 3,
    required this.minAppVersion,
    required this.updatedAt,
    required this.updatedBy,
  });

  // Default settings
  static SystemSettingsModel get defaultSettings => SystemSettingsModel(
    allowAnonymousLogin: true,
    maintenanceMode: false,
    globalContentCreationEnabled: true,
    maxPlaceImages: 15,
    maxPlaceVideos: 5,
    maxPostImages: 10,
    maxPostVideos: 3,
    minAppVersion: '1.0.0',
    updatedAt: DateTime.now(),
    updatedBy: 'system',
  );

  // From Firestore
  factory SystemSettingsModel.fromJson(Map<String, dynamic> json) {
    return SystemSettingsModel(
      allowAnonymousLogin: json['allowAnonymousLogin'] ?? true,
      maintenanceMode: json['maintenanceMode'] ?? false,
      globalContentCreationEnabled:
          json['globalContentCreationEnabled'] ?? true,
      maxPlaceImages: json['maxPlaceImages'] ?? 15,
      maxPlaceVideos: json['maxPlaceVideos'] ?? 5,
      maxPostImages: json['maxPostImages'] ?? 10,
      maxPostVideos: json['maxPostVideos'] ?? 3,
      minAppVersion: json['minAppVersion'] ?? '1.0.0',
      updatedAt: (json['updatedAt'] as Timestamp).toDate(),
      updatedBy: json['updatedBy'] ?? 'system',
    );
  }

  // To Firestore
  Map<String, dynamic> toJson() {
    return {
      'allowAnonymousLogin': allowAnonymousLogin,
      'maintenanceMode': maintenanceMode,
      'globalContentCreationEnabled': globalContentCreationEnabled,
      'maxPlaceImages': maxPlaceImages,
      'maxPlaceVideos': maxPlaceVideos,
      'maxPostImages': maxPostImages,
      'maxPostVideos': maxPostVideos,
      'minAppVersion': minAppVersion,
      'updatedAt': Timestamp.fromDate(updatedAt),
      'updatedBy': updatedBy,
    };
  }

  // Copy with
  SystemSettingsModel copyWith({
    bool? allowAnonymousLogin,
    bool? maintenanceMode,
    bool? globalContentCreationEnabled,
    int? maxPlaceImages,
    int? maxPlaceVideos,
    int? maxPostImages,
    int? maxPostVideos,
    String? minAppVersion,
    DateTime? updatedAt,
    String? updatedBy,
  }) {
    return SystemSettingsModel(
      allowAnonymousLogin: allowAnonymousLogin ?? this.allowAnonymousLogin,
      maintenanceMode: maintenanceMode ?? this.maintenanceMode,
      globalContentCreationEnabled:
          globalContentCreationEnabled ?? this.globalContentCreationEnabled,
      maxPlaceImages: maxPlaceImages ?? this.maxPlaceImages,
      maxPlaceVideos: maxPlaceVideos ?? this.maxPlaceVideos,
      maxPostImages: maxPostImages ?? this.maxPostImages,
      maxPostVideos: maxPostVideos ?? this.maxPostVideos,
      minAppVersion: minAppVersion ?? this.minAppVersion,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
}
