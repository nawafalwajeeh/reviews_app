import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/features/review/controllers/favourite_controller.dart';
import 'package:reviews_app/utils/exceptions/firebase_auth_exceptions.dart';
import 'package:reviews_app/utils/exceptions/firebase_exceptions.dart';
import 'package:reviews_app/utils/exceptions/format_exceptions.dart';
import 'package:reviews_app/utils/exceptions/platform_exceptions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../features/review/controllers/place_controller.dart';
import '../../../features/review/models/place_model.dart';
import '../../../localization/app_localizations.dart';
import 'package:reviews_app/utils/logging/logger.dart';

import '../../../utils/local_storage/storage_utility.dart';

/// Repository class for user-related operations.
class UserRepository extends GetxController {
  static UserRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Function to save user data to Firestore.
  Future<void> saveUserRecord(UserModel user) async {
    try {
      await _db.collection('Users').doc(user.id).set(user.toJson());
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }
  /// Function to fetch user details based on user ID.
  Future<UserModel> fetchUserDetails() async {
    try {
      final uid = AuthenticationRepository.instance.authUser?.uid;

      //  Explicitly check if the user is authenticated (UID is available)
      if (uid == null || uid.isEmpty) {
        return UserModel.empty();
      }

      final documentSnapshot = await _db.collection('Users').doc(uid).get();
      if (documentSnapshot.exists) {
        return UserModel.fromSnapshot(documentSnapshot);
      } else {
        return UserModel.empty();
      }
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Fetch user by ID
  Future<UserModel> fetchUserById(String userId) async {
    try {
      final documentSnapshot = await _db.collection('Users').doc(userId).get();
      if (documentSnapshot.exists) {
        return UserModel.fromSnapshot(documentSnapshot);
      } else {
        return UserModel.empty();
      }
    } catch (e) {
      return UserModel.empty();
    }
  }

  /// Get User Stream by ID (for real-time presence)
  Stream<UserModel> getUserStream(String userId) {
    return _db
        .collection('Users')
        .doc(userId)
        .snapshots()
        .map((snapshot) => UserModel.fromSnapshot(snapshot));
  }

  /// Function to update user deta in Firestore.
  Future<void> updateUserDetails(UserModel updatedUser) async {
    try {
      await _db
          .collection('Users')
          .doc(updatedUser.id)
          .update(updatedUser.toJson());
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Function to update any field in specific Users Collection.
  Future<void> updateSingleField(Map<String, dynamic> json) async {
    try {
      await _db
          .collection('Users')
          .doc(AuthenticationRepository.instance.authUser?.uid)
          .update(json);
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Update User Presence (Online/Offline)
  Future<void> updateUserPresence(bool isOnline) async {
    try {
      final uid = AuthenticationRepository.instance.authUser?.uid;
      if (uid == null || uid.isEmpty) return;

      await _db.collection('Users').doc(uid).update({
        'IsOnline': isOnline,
        'LastSeen': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      AppLoggerHelper.error('Error updating user presence: $e');
    }
  }

  /// Deep Delete: Function to remove all user data across Firestore.
  Future<void> deleteUserCompletely(String userId) async {
    try {
      final placeController = PlaceController.instance;
      // 1. Delete Places created by user
      final placesQuery = await _db
          .collection('Places')
          .where('UserId', isEqualTo: userId)
          .get();
      for (final doc in placesQuery.docs) {
        final place = PlaceModel.fromSnapshot(doc);
        await placeController.deletePlace(place);
        placeController.featuredPlaces.removeWhere((p) => p.id == place.id);
        placeController.places.removeWhere((p) => p.id == place.id);
        placeController.categoryPlaces.removeWhere(
          (p) => p.id == place.id,
        ); // NEW: Remove from category list

        await doc.reference.delete();
      }

      // 2. Delete Posts created by user
      final postsQuery = await _db
          .collection('Posts')
          .where('userId', isEqualTo: userId)
          .get();
      for (final doc in postsQuery.docs) {
        final postId = doc.id;

        // Delete Post Comments Sub-collection
        final postComments = await _db
            .collection('Posts')
            .doc(postId)
            .collection('Comments')
            .get();
        for (final commentDoc in postComments.docs) {
          // Delete Replies for each comment
          final replies = await commentDoc.reference
              .collection('Replies')
              .get();
          for (final reply in replies.docs) {
            await reply.reference.delete();
          }
          await commentDoc.reference.delete();
        }

        // Delete Post Views Sub-collection
        final postViews = await _db
            .collection('Posts')
            .doc(postId)
            .collection('Views')
            .get();
        for (final viewDoc in postViews.docs) {
          await viewDoc.reference.delete();
        }

        // Delete the post itself
        await doc.reference.delete();
      }

      // 3. Social Cleanup: Remove user from followers/following of others
      final userDoc = await _db.collection('Users').doc(userId).get();
      if (userDoc.exists) {
        final data = userDoc.data() ?? {};
        final followers = List<String>.from(data['followers'] ?? []);
        final following = List<String>.from(data['following'] ?? []);

        final batch = _db.batch();

        // Remove from followers arrays of people they followed
        for (final followedId in following) {
          batch.update(_db.collection('Users').doc(followedId), {
            'followers': FieldValue.arrayRemove([userId]),
          });
        }

        // Remove from following arrays of people who followed them
        for (final followerId in followers) {
          batch.update(_db.collection('Users').doc(followerId), {
            'following': FieldValue.arrayRemove([userId]),
          });
        }

        // 4. Delete top-level Comments (if any exist outside sub-collections)
        final commentsQuery = await _db
            .collection('Comments')
            .where('userId', isEqualTo: userId)
            .get();
        for (final doc in commentsQuery.docs) {
          batch.delete(doc.reference);
        }

        // 5. Delete Chat Rooms & Messages
        final chatRoomsQuery = await _db
            .collection('ChatRooms')
            .where('participants', arrayContains: userId)
            .get();

        for (final roomDoc in chatRoomsQuery.docs) {
          // Delete Messages Sub-collection
          final messages = await roomDoc.reference.collection('Messages').get();
          for (final msg in messages.docs) {
            await msg.reference.delete();
          }
          // Delete Chat Room
          await roomDoc.reference.delete();
        }
        // 5.5 Delete User Sub-collections (Notifications, Addresses)
        final userRef = _db.collection('Users').doc(userId);
        // Delete Notifications subcollection
        final notifications = await userRef.collection('Notifications').get();
        for (final notifDoc in notifications.docs) {
          batch.delete(notifDoc.reference);
        }

        // Delete Addresses subcollection
        final addresses = await userRef.collection('Addresses').get();
        for (final addressDoc in addresses.docs) {
          batch.delete(addressDoc.reference);
        }

        // 6. Delete Supabase Storage Files (Profile & Posts)
        try {
          // Note: Sub-folder deletion ('Users/Profile/userId/') usually requires listing files first
          // Supabase Storage 'remove' takes a list of paths.
          // Since we can't easily list *all* recursive files safely without a function,
          // we attempt to delete known paths or use specific buckets logic if structure is flat.

          // Assuming structure: Images/Users/Profile/{userId}/...
          // We will attempt to list and delete files in these prefixes.

          final storage = Supabase.instance.client.storage;

          // Helper to delete folder contents
          Future<void> deleteFolder(String bucket, String prefix) async {
            try {
              final List<FileObject> objects = await storage
                  .from(bucket)
                  .list(path: prefix);
              if (objects.isNotEmpty) {
                final paths = objects.map((e) => '$prefix/${e.name}').toList();
                await storage.from(bucket).remove(paths);
              }
            } catch (e) {
              AppLoggerHelper.error('Error cleaning storage $prefix: $e');
            }
          }

          // await deleteFolder('Images', 'Places/$userId');
          // await deleteFolder('Images', 'Places/$userId');

          await deleteFolder('Images', 'Places/Images/$userId');
          await deleteFolder('Images', 'Places/Videos/$userId');

          // Delete Profile Images
          await deleteFolder('Images', 'Users/Profile/$userId');

          // Delete Post Videos/Images (if organized by user)
          // Adjust paths based on your actual storage structure
          await deleteFolder('Images', 'Posts/Images/$userId');
          await deleteFolder('Images', 'Posts/Videos/$userId');
        } catch (e) {
          AppLoggerHelper.error('Error deleting storage files: $e');
          // Don't block account deletion for storage errors
        }

        // 7. Delete User Record
        batch.delete(_db.collection('Users').doc(userId));

        await batch.commit();

        // 9. Clear Local Storage
        await AppLocalStorage.instance().clearAll();

        // 10. Clear Controller states
        if (FavouritesController.instance.initialized) {
          FavouritesController.instance.clearFavorites();
        }
      }
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Function to update any field in specific Users Collection.
  Future<void> removeUserRecord(String userId) async {
    try {
      await deleteUserCompletely(userId);
    } catch (e) {
      throw e.toString();
    }
  }

  /// Function to fetch all User IDs from Firestore
  Future<List<String>> getAllUserIds() async {
    try {
      // fetch all documents from the 'Users' collection
      final querySnapshot = await _db.collection('Users').get();

      final List<String> userIds = querySnapshot.docs
          .map((document) => document.id)
          .toList();
      return userIds;
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Fetch users by a list of IDs (chunked)
  Future<List<UserModel>> fetchUsersByIds(List<String> userIds) async {
    try {
      if (userIds.isEmpty) return [];

      final users = <UserModel>[];
      // Firestore 'whereIn' is limited to 10 items
      for (var i = 0; i < userIds.length; i += 10) {
        final chunk = userIds.sublist(
          i,
          i + 10 > userIds.length ? userIds.length : i + 10,
        );

        final snapshot = await _db
            .collection('Users')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        users.addAll(snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)));
      }

      return users;
    } catch (e) {
      AppLoggerHelper.error('Error fetching users by IDs: $e');
      return [];
    }
  }

  /// Upload any Image
  Future<String> uploadImage(
    String path,
    XFile image, {
    String bucketName = 'Images',
  }) async {
    try {
      // use firebase storage
      //---------------------------------
      // final ref = FirebaseStorage.instance.ref(path).child(image.name);
      // await ref.putFile(File(image.path));
      // final url = await ref.getDownloadURL();
      // return url;
      //---------------------------------

      // use supaBase Storage
      // 1. Read image bytes
      final bytes = await image.readAsBytes();
      final fileName = '$path/${image.name}';

      // 2. Upload the file to Supabase Storage
      final String() = await Supabase.instance.client.storage
          .from(bucketName)
          .uploadBinary(fileName, bytes);

      // If uploadBinary throws, it will be caught by catch below.
      // uploadedPath is the path of the uploaded file.

      // 3. Get the public URL of the uploaded image
      final url = Supabase.instance.client.storage
          .from(bucketName)
          .getPublicUrl(fileName);

      return url;
    } on StorageException catch (e) {
      // Supabase Storage-specific error handling.
      throw e.message;
    } on FirebaseAuthException catch (e) {
      throw AppFirebaseAuthException(e.code).message;
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } on FormatException catch (_) {
      throw AppFormatException();
    } on PlatformException catch (e) {
      throw AppPlatformException(e.code).message;
    } catch (e) {
      // throw 'Something went wrong. Please try again.';
      throw txt.somethingWentWrong;
    }
  }

  /// Get all creators (users who have created places)
  Stream<List<UserModel>> getAllCreatorsStream() {
    return _db
        .collection('Users')
        .where('hasCreatedPlaces', isEqualTo: true)
        .orderBy('joinDate', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList(),
        );
  }

  /// Get creator by ID
  Future<UserModel?> getCreatorById(String creatorId) async {
    try {
      final doc = await _db.collection('Users').doc(creatorId).get();
      if (doc.exists) {
        return UserModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get places created by a specific creator
  Stream<List<PlaceModel>> getPlacesByCreator(String creatorId) {
    return _db
        .collection('Places')
        .where('UserId', isEqualTo: creatorId)
        .orderBy('DateAdded', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => PlaceModel.fromSnapshot(doc)).toList(),
        );
  }

  /// Get all creators (users who have created places)
  Future<List<UserModel>> getAllCreators() async {
    try {
      final placesQuery = await _db.collection('Places').get();
      final creatorIds = <String>{};

      for (final doc in placesQuery.docs) {
        final data = doc.data();
        final userId = data['UserId'] as String?;
        if (userId != null && userId.isNotEmpty) {
          creatorIds.add(userId);
        }
      }

      if (creatorIds.isEmpty) return [];

      final users = <UserModel>[];
      for (final userId in creatorIds) {
        final userDoc = await _db.collection('Users').doc(userId).get();
        if (userDoc.exists) {
          users.add(UserModel.fromSnapshot(userDoc));
        }
      }

      return users;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Get creator by ID with followers info
  Future<UserModel?> getCreatorWithStats(String creatorId) async {
    try {
      final creatorDoc = await _db.collection('Users').doc(creatorId).get();
      if (creatorDoc.exists) {
        final user = UserModel.fromSnapshot(creatorDoc);

        // Get places count
        await _db
            .collection('Places')
            .where('UserId', isEqualTo: creatorId)
            .count()
            .get();

        // Get followers count
        final _ = await _db
            .collection('Users')
            .where('following', arrayContains: creatorId)
            .count()
            .get();

        // You might want to extend UserModel or create a separate DTO
        return user;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get followers list for a creator
  Future<List<UserModel>> getCreatorFollowers(String creatorId) async {
    try {
      final followersQuery = await _db
          .collection('Users')
          .where('following', arrayContains: creatorId)
          .get();

      return followersQuery.docs
          .map((doc) => UserModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get Following IDs
  Future<List<String>> getFollowingIds(String userId) async {
    try {
      final doc = await _db.collection('Users').doc(userId).get();
      if (doc.exists) {
        final data = doc.data() ?? {};
        return List<String>.from(data['following'] ?? []);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Fetch Followers Paginated
  Future<({List<UserModel> users, DocumentSnapshot? lastDoc})>
  fetchFollowersPaginated({
    required String uid,
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      var query = _db
          .collection('Users')
          .where('following', arrayContains: uid)
          .limit(limit);

      debugPrint(
        '🔍 fetchFollowersPaginated: Querying users where following contains "$uid"',
      );

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      final users = snapshot.docs
          .map((doc) => UserModel.fromSnapshot(doc))
          .toList();
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;
      return (users: users, lastDoc: lastDoc);
    } catch (e) {
      AppLoggerHelper.error('Error fetching followers: $e');
      return (users: <UserModel>[], lastDoc: null);
    }
  }

  // In UserRepository class, update/add these methods:

  /// Ban a user
  Future<void> banUser(String userId) async {
    try {
      await _db.collection('Users').doc(userId).update({'IsBanned': true});
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Unban a user
  Future<void> unbanUser(String userId) async {
    try {
      await _db.collection('Users').doc(userId).update({'IsBanned': false});
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Get following list for a user
  Future<List<UserModel>> getUserFollowing(String userId) async {
    try {
      final userDoc = await _db.collection('Users').doc(userId).get();
      if (userDoc.exists) {
        final data = userDoc.data() ?? {};
        final following =
            (data['following'] as List<dynamic>?)?.cast<String>() ?? [];

        if (following.isEmpty) return [];

        final followingUsers = <UserModel>[];
        for (final followingId in following) {
          final followingDoc = await _db
              .collection('Users')
              .doc(followingId)
              .get();
          if (followingDoc.exists) {
            followingUsers.add(UserModel.fromSnapshot(followingDoc));
          }
        }

        return followingUsers;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  // In UserRepository - Add these methods:

  /// Toggle follow creator - This should exist
  Future<void> toggleFollowCreator(String creatorId, String userId) async {
    try {
      final userRef = _db.collection('Users').doc(userId);
      final creatorRef = _db.collection('Users').doc(creatorId);

      // Get current follow status
      final userDoc = await userRef.get();
      final creatorDoc = await creatorRef.get();

      if (!userDoc.exists || !creatorDoc.exists) return;

      final userData = userDoc.data()!;
      final creatorData = creatorDoc.data()!;

      // Get current arrays
      final userFollowing = List<String>.from(userData['following'] ?? []);
      final creatorFollowers = List<String>.from(
        creatorData['followers'] ?? [],
      );

      if (userFollowing.contains(creatorId)) {
        // Unfollow
        userFollowing.remove(creatorId);
        creatorFollowers.remove(userId);
      } else {
        // Follow
        userFollowing.add(creatorId);
        creatorFollowers.add(userId);
      }

      // Update both documents in a batch
      final batch = _db.batch();
      batch.update(userRef, {'following': userFollowing});
      batch.update(creatorRef, {'followers': creatorFollowers});

      await batch.commit();
    } on FirebaseException catch (e) {
      throw AppFirebaseException(e.code).message;
    } catch (e) {
      throw txt.somethingWentWrong;
    }
  }

  /// Get followers list with user details
  Stream<List<UserModel>> getFollowersStream(String creatorId) {
    // Prevent empty document path error
    if (creatorId.isEmpty) {
      return Stream.value([]);
    }

    return _db.collection('Users').doc(creatorId).snapshots().asyncMap((
      snapshot,
    ) async {
      if (!snapshot.exists) return [];

      final data = snapshot.data()!;
      final followers = List<String>.from(data['followers'] ?? []);

      if (followers.isEmpty) return [];

      final users = <UserModel>[];
      for (final followerId in followers) {
        try {
          final userDoc = await _db.collection('Users').doc(followerId).get();
          if (userDoc.exists) {
            users.add(UserModel.fromSnapshot(userDoc));
          }
        } catch (e) {
          AppLoggerHelper.error('Error fetching follower $followerId: $e');
        }
      }

      return users;
    });
  }

  /// Get following list with user details
  Stream<List<UserModel>> getFollowingStream(String userId) {
    // Prevent empty document path error
    if (userId.isEmpty) {
      return Stream.value([]);
    }

    return _db.collection('Users').doc(userId).snapshots().asyncMap((
      snapshot,
    ) async {
      if (!snapshot.exists) return [];

      final data = snapshot.data()!;
      final following = List<String>.from(data['following'] ?? []);

      if (following.isEmpty) return [];

      final users = <UserModel>[];
      for (final followingId in following) {
        try {
          final userDoc = await _db.collection('Users').doc(followingId).get();
          if (userDoc.exists) {
            users.add(UserModel.fromSnapshot(userDoc));
          }
        } catch (e) {
          AppLoggerHelper.error('Error fetching following $followingId: $e');
        }
      }

      return users;
    });
  }

  // In UserRepository class, add this method:
  /// Get list of users that a specific creator is following
  Stream<List<UserModel>> getCreatorFollowingStream(String creatorId) {
    return _db.collection('Users').doc(creatorId).snapshots().asyncMap((
      snapshot,
    ) async {
      if (!snapshot.exists) return [];

      final data = snapshot.data()!;
      final followingIds = List<String>.from(data['following'] ?? []);

      if (followingIds.isEmpty) return [];

      // Fetch user details for each ID (in chunks of 10 for Firestore)
      final users = <UserModel>[];

      for (var i = 0; i < followingIds.length; i += 10) {
        final chunk = followingIds.sublist(
          i,
          i + 10 > followingIds.length ? followingIds.length : i + 10,
        );

        final usersSnapshot = await _db
            .collection('Users')
            .where(FieldPath.documentId, whereIn: chunk)
            .get();

        users.addAll(
          usersSnapshot.docs.map((doc) => UserModel.fromSnapshot(doc)),
        );
      }

      return users;
    });
  }

  /// Get count of users following a user
  Stream<int> getFollowersCountStream(String userId) {
    return _db.collection('Users').doc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists) return 0;
      final data = snapshot.data()!;
      final followers = List<String>.from(data['followers'] ?? []);
      return followers.length;
    });
  }

  /// Get count of users a user is following
  Stream<int> getFollowingCountStream(String userId) {
    return _db.collection('Users').doc(userId).snapshots().map((snapshot) {
      if (!snapshot.exists) return 0;
      final data = snapshot.data()!;
      final following = List<String>.from(data['following'] ?? []);
      return following.length;
    });
  }

  // migration_add_follow_fields.dart
  Future<void> migrateAddFollowFields() async {
    try {
      final db = FirebaseFirestore.instance;

      // Get all users
      final usersSnapshot = await db.collection('Users').get();

      for (final userDoc in usersSnapshot.docs) {
        final data = userDoc.data();

        // Add followers array if it doesn't exist
        if (!data.containsKey('followers')) {
          await userDoc.reference.update({
            'followers': [], // Array of user IDs who follow this user
          });
        }

        // Add following array if it doesn't exist
        if (!data.containsKey('following')) {
          await userDoc.reference.update({
            'following': [], // Array of user IDs this user follows
          });
        }
      }
    } catch (e) {
      AppLoggerHelper.error('Error adding follow fields: $e');
    }
  }

  /// Fetch Creators (Users with hasCreatedPlaces = true) Paginated
  Future<({List<UserModel> creators, DocumentSnapshot? lastDoc})>
  fetchCreatorsPaginated({int limit = 10, DocumentSnapshot? startAfter}) async {
    try {
      // TEMPORARY: Removed orderBy to test if Firestore index is missing
      Query query = _db
          .collection('Users')
          .where('hasCreatedPlaces', isEqualTo: true)
          // .orderBy('joinDate', descending: true) // Commented out temporarily
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();

      final creators = snapshot.docs
          .map(
            (doc) => UserModel.fromSnapshot(
              doc as DocumentSnapshot<Map<String, dynamic>>,
            ),
          )
          .toList();
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return (creators: creators, lastDoc: lastDoc);
    } catch (e) {
      AppLoggerHelper.error('Error fetching creators paginated: $e');
      throw txt.somethingWentWrong;
    }
  }

  /// Server-side search for creators (by FullName)
  Future<List<UserModel>> searchCreatorsServerSide(String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _db
          .collection('Users')
          .where('hasCreatedPlaces', isEqualTo: true)
          .where('FullName', isGreaterThanOrEqualTo: query)
          .where('FullName', isLessThan: '$query\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)).toList();
    } catch (e) {
      AppLoggerHelper.error('Error searching creators: $e');
      return [];
    }
  }

  Future<void> runMigration() async {
    try {
      final usersSnapshot = await _db.collection('Users').limit(100).get();

      for (final doc in usersSnapshot.docs) {
        final data = doc.data();
        final updates = <String, dynamic>{};

        if (data['hasCreatedPlaces'] == null) {
          updates['hasCreatedPlaces'] = false;
        }

        if (data['IsTopCreator'] == null && data['isTopCreator'] == null) {
          updates['isTopCreator'] = false;
        }

        if (data['CanCreateContent'] == null &&
            data['canCreateContent'] == null) {
          updates['canCreateContent'] = true;
        }

        if (updates.isNotEmpty) {
          await doc.reference.update(updates);
        }
      }

      print('✅ Background migration completed');
    } catch (e) {
      print('⚠️ Background migration failed: $e');
    }
  }
}
