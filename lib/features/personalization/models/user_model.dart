import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/utils/formatters/formatter.dart';

// import '../../shop/models/cart_model.dart';
import 'address_model.dart';

class UserModel {
  // Keep those values final which you do not want to update
  final String? id;
  String firstName;
  String lastName;
  String userName;
  final String email;
  String phoneNumber;
  String profilePicture;
  final List<AddressModel>? addresses;
  String? gender;
  DateTime? birthDate;
  bool isOnline;
  DateTime? lastSeen;
  double balance;
  String bio;
  final bool isAdmin;
  final bool isBanned;
  final String role; // 'user', 'admin', 'superAdmin'
  bool hasCreatedPlaces;
  bool isTopCreator;
  bool canCreateContent;
  DateTime? createdAt;

  /// Constructor for UserModel
  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.userName,
    required this.email,
    required this.phoneNumber,
    required this.profilePicture,
    this.addresses,
    this.gender,
    this.birthDate,
    this.isOnline = false,
    this.lastSeen,
    this.balance = 0.0,
    this.bio = '',
    this.isAdmin = false,
    this.isBanned = false,
    this.role = 'user',
    this.hasCreatedPlaces = false,
    this.isTopCreator = false,
    this.canCreateContent = true,
    this.createdAt,
  });

  /*
    ✅ Role Field Values
    The 
    Role
    field can be:

  'user' - Regular user (default for everyone)
  'admin' - Admin (can manage content, users, send notifications)
  'superAdmin' - Super Admin (can do everything + promote/demote admins)
  
  */

  /// Helper function to get the full name
  String get fullName => '$firstName $lastName';

  /// Helper function to format phone number
  String get formattedPhoneNo => AppFormatter.formatPhoneNumber(phoneNumber);

  /// static function to split full name into first and last name.
  static List<String> nameParts(String fullName) => fullName.split(' ');

  /// static function to generate a username from the full name.
  static String generateUsername(String fullName) {
    List<String> nameParts = fullName.split(' ');
    String firstName = nameParts[0].toLowerCase();
    String lastName = nameParts.length > 1 ? nameParts[1].toLowerCase() : '';

    String camelCaseUsername = '$firstName$lastName';
    String usernameWithPrefix = camelCaseUsername;
    return usernameWithPrefix;
  }

  /// static method to create instance without send parameters
  /// for example:
  /// ```dart
  /// final user = UserModel.empty()
  /// ```
  static UserModel empty() => UserModel(
    id: '',
    firstName: '',
    lastName: '',
    userName: '',
    email: '',
    phoneNumber: '',
    profilePicture: '',
    bio: '',
    isAdmin: false,
    isBanned: false,
    role: 'user',
    hasCreatedPlaces: false,
    isTopCreator: false,
    canCreateContent: true,
    createdAt: null,
    // addresses: [],
  );

  /// method to convert from [UserModel] to [json]
  Map<String, dynamic> toJson() => {
    'FirstName': firstName,
    'LastName': lastName,
    'Username': userName,
    'Email': email,
    'PhoneNumber': phoneNumber,
    'ProfilePicture': profilePicture,
    'Gender': gender,
    'BirthDate': birthDate?.toIso8601String(),
    'IsOnline': isOnline,
    'LastSeen': lastSeen?.toIso8601String(),
    'Balance': balance,
    'Bio': bio,
    'IsAdmin': isAdmin,
    'IsBanned': isBanned,
    'Role': role,
    'hasCreatedPlaces': hasCreatedPlaces,
    'IsTopCreator': isTopCreator,
    'CanCreateContent': canCreateContent,
    'CreatedAt': createdAt?.toIso8601String(),
    // 'Addresses': addresses?.map((e) => e.toJson()).toList(),
  };

  /// convert from [json] to  [UserModel]
  factory UserModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    if (document.data() != null) {
      final data = document.data()!;
      return UserModel(
        id: document.id,
        firstName: data['FirstName'] ?? '',
        lastName: data['LastName'] ?? '',
        userName: data['Username'] ?? '',
        email: data['Email'] ?? '',
        phoneNumber: data['PhoneNumber'] ?? '',
        profilePicture: data['ProfilePicture'] ?? '',
        gender: data['Gender'],
        birthDate: data['BirthDate'] != null
            ? DateTime.parse(data['BirthDate'])
            : null,
        isOnline: data['IsOnline'] ?? false,
        lastSeen: data['LastSeen'] != null
            ? DateTime.parse(data['LastSeen'])
            : null,
        balance: (data['Balance'] ?? 0.0).toDouble(),
        bio: data['Bio'] ?? '',
        isAdmin: data['IsAdmin'] ?? false,
        isBanned: data['IsBanned'] ?? false,
        role: data['Role'] ?? 'user',
        hasCreatedPlaces: data['hasCreatedPlaces'] ?? false,
        isTopCreator: data['IsTopCreator'] ?? data['isTopCreator'] ?? false,
        canCreateContent: data['CanCreateContent'] ?? true,
        createdAt: data['CreatedAt'] != null
            ? DateTime.tryParse(data['CreatedAt'].toString())
            : data['joinDate'] != null
            ? DateTime.tryParse(data['joinDate'].toString())
            : null,
      );
    } else {
      return empty();
    }
  }
  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? userName,
    String? email,
    String? phoneNumber,
    String? profilePicture,
    List<AddressModel>? addresses,
    String? gender,
    DateTime? birthDate,
    bool? isOnline,
    DateTime? lastSeen,
    double? balance,
    String? bio,
    bool? isAdmin,
    bool? isBanned,
    String? role,
    bool? hasCreatedPlaces,
    bool? isTopCreator,
    bool? canCreateContent,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePicture: profilePicture ?? this.profilePicture,
      addresses: addresses ?? this.addresses,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      balance: balance ?? this.balance,
      bio: bio ?? this.bio,
      isAdmin: isAdmin ?? this.isAdmin,
      isBanned: isBanned ?? this.isBanned,
      role: role ?? this.role,
      hasCreatedPlaces: hasCreatedPlaces ?? this.hasCreatedPlaces,
      isTopCreator: isTopCreator ?? this.isTopCreator,
      canCreateContent: canCreateContent ?? this.canCreateContent,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
