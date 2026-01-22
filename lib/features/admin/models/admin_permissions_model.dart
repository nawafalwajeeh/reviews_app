class AdminPermissionsModel {
  final bool canManageUsers;
  final bool canManageContent;
  final bool canSendNotifications;
  final bool canViewReports;
  final bool canManageCategories;
  final bool canManageSystem;

  AdminPermissionsModel({
    this.canManageUsers = false,
    this.canManageContent = false,
    this.canSendNotifications = false,
    this.canViewReports = false,
    this.canManageCategories = false,
    this.canManageSystem = false,
  });

  // Default permissions for regular admin
  static AdminPermissionsModel get defaultAdmin => AdminPermissionsModel(
    canManageUsers: true,
    canManageContent: false,
    canSendNotifications: true,
    canViewReports: true,
    canManageCategories: false,
    canManageSystem: false,
  );

  // Full permissions for super admin
  static AdminPermissionsModel get superAdmin => AdminPermissionsModel(
    canManageUsers: true,
    canManageContent: true,
    canSendNotifications: true,
    canViewReports: true,
    canManageCategories: true,
    canManageSystem: true,
  );

  // From Firestore
  factory AdminPermissionsModel.fromJson(Map<String, dynamic> json) {
    return AdminPermissionsModel(
      canManageUsers: json['canManageUsers'] ?? false,
      canManageContent: json['canManageContent'] ?? false,
      canSendNotifications: json['canSendNotifications'] ?? false,
      canViewReports: json['canViewReports'] ?? false,
      canManageCategories: json['canManageCategories'] ?? false,
      canManageSystem: json['canManageSystem'] ?? false,
    );
  }

  // To Firestore
  Map<String, dynamic> toJson() {
    return {
      'canManageUsers': canManageUsers,
      'canManageContent': canManageContent,
      'canSendNotifications': canSendNotifications,
      'canViewReports': canViewReports,
      'canManageCategories': canManageCategories,
      'canManageSystem': canManageSystem,
    };
  }

  // Check if has permission
  bool hasPermission(String permission) {
    switch (permission) {
      case 'users':
        return canManageUsers;
      case 'content':
        return canManageContent;
      case 'notifications':
        return canSendNotifications;
      case 'reports':
        return canViewReports;
      case 'categories':
        return canManageCategories;
      case 'system':
        return canManageSystem;
      default:
        return false;
    }
  }

  // Copy with
  AdminPermissionsModel copyWith({
    bool? canManageUsers,
    bool? canManageContent,
    bool? canSendNotifications,
    bool? canViewReports,
    bool? canManageCategories,
    bool? canManageSystem,
  }) {
    return AdminPermissionsModel(
      canManageUsers: canManageUsers ?? this.canManageUsers,
      canManageContent: canManageContent ?? this.canManageContent,
      canSendNotifications: canSendNotifications ?? this.canSendNotifications,
      canViewReports: canViewReports ?? this.canViewReports,
      canManageCategories: canManageCategories ?? this.canManageCategories,
      canManageSystem: canManageSystem ?? this.canManageSystem,
    );
  }
}
