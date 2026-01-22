import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/utils/logging/logger.dart';

/// One-time migration script to add new fields to existing users
/// Run this ONCE to update all existing user documents with:
/// - IsAdmin: false (default)
/// - IsBanned: false (default)
/// - Role: 'user' (default)
class UserFieldsMigration {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Run the migration for all users
  static Future<void> migrateAllUsers() async {
    try {
      AppLoggerHelper.info('Starting user fields migration...');

      // Get all users
      final usersSnapshot = await _db.collection('Users').get();

      int totalUsers = usersSnapshot.docs.length;
      int updatedCount = 0;
      int skippedCount = 0;

      AppLoggerHelper.info('Found $totalUsers users to check');

      // Use batch for efficient updates (max 500 per batch)
      WriteBatch batch = _db.batch();
      int batchCount = 0;

      for (var userDoc in usersSnapshot.docs) {
        final data = userDoc.data();
        bool needsUpdate = false;
        Map<String, dynamic> updates = {};

        // Check and add IsAdmin if missing
        if (!data.containsKey('IsAdmin')) {
          updates['IsAdmin'] = false;
          needsUpdate = true;
        }

        // Check and add IsBanned if missing
        if (!data.containsKey('IsBanned')) {
          updates['IsBanned'] = false;
          needsUpdate = true;
        }

        // Check and add Role if missing
        if (!data.containsKey('Role')) {
          updates['Role'] = 'user';
          needsUpdate = true;
        }

        if (needsUpdate) {
          batch.update(userDoc.reference, updates);
          updatedCount++;
          batchCount++;

          // Commit batch every 500 operations
          if (batchCount >= 500) {
            await batch.commit();
            AppLoggerHelper.info('Committed batch of $batchCount updates');
            batch = _db.batch();
            batchCount = 0;
          }
        } else {
          skippedCount++;
        }
      }

      // Commit remaining updates
      if (batchCount > 0) {
        await batch.commit();
        AppLoggerHelper.info('Committed final batch of $batchCount updates');
      }

      AppLoggerHelper.info(
        'Migration completed! Updated: $updatedCount, Skipped: $skippedCount, Total: $totalUsers',
      );

      return;
    } catch (e) {
      AppLoggerHelper.error('Migration failed: $e');
      rethrow;
    }
  }

  /// Migrate a single user by ID (useful for testing)
  static Future<void> migrateSingleUser(String userId) async {
    try {
      final userDoc = await _db.collection('Users').doc(userId).get();

      if (!userDoc.exists) {
        AppLoggerHelper.warning('User $userId not found');
        return;
      }

      final data = userDoc.data()!;
      Map<String, dynamic> updates = {};

      if (!data.containsKey('IsAdmin')) {
        updates['IsAdmin'] = false;
      }

      if (!data.containsKey('IsBanned')) {
        updates['IsBanned'] = false;
      }

      if (!data.containsKey('Role')) {
        updates['Role'] = 'user';
      }

      if (updates.isNotEmpty) {
        await userDoc.reference.update(updates);
        AppLoggerHelper.info(
          'Updated user $userId with fields: ${updates.keys.join(", ")}',
        );
      } else {
        AppLoggerHelper.info('User $userId already has all fields');
      }
    } catch (e) {
      AppLoggerHelper.error('Failed to migrate user $userId: $e');
      rethrow;
    }
  }

  /// Check how many users need migration (dry run)
  static Future<Map<String, int>> checkMigrationStatus() async {
    try {
      final usersSnapshot = await _db.collection('Users').get();

      int needsIsAdmin = 0;
      int needsIsBanned = 0;
      int needsRole = 0;
      int fullyMigrated = 0;

      for (var userDoc in usersSnapshot.docs) {
        final data = userDoc.data();
        bool hasAll = true;

        if (!data.containsKey('IsAdmin')) {
          needsIsAdmin++;
          hasAll = false;
        }

        if (!data.containsKey('IsBanned')) {
          needsIsBanned++;
          hasAll = false;
        }

        if (!data.containsKey('Role')) {
          needsRole++;
          hasAll = false;
        }

        if (hasAll) {
          fullyMigrated++;
        }
      }

      return {
        'total': usersSnapshot.docs.length,
        'needsIsAdmin': needsIsAdmin,
        'needsIsBanned': needsIsBanned,
        'needsRole': needsRole,
        'fullyMigrated': fullyMigrated,
      };
    } catch (e) {
      AppLoggerHelper.error('Failed to check migration status: $e');
      rethrow;
    }
  }

  /// Make a specific user a Super Admin by email
  static Future<void> makeSuperAdmin(String userEmail) async {
    try {
      final usersSnapshot = await _db
          .collection('Users')
          .where('Email', isEqualTo: userEmail)
          .limit(1)
          .get();

      if (usersSnapshot.docs.isEmpty) {
        AppLoggerHelper.warning('User with email $userEmail not found');
        throw Exception('User not found');
      }

      final userDoc = usersSnapshot.docs.first;
      await userDoc.reference.update({'Role': 'superAdmin', 'IsAdmin': true});

      AppLoggerHelper.info('User $userEmail is now a Super Admin');
    } catch (e) {
      AppLoggerHelper.error('Failed to make user super admin: $e');
      rethrow;
    }
  }
}
