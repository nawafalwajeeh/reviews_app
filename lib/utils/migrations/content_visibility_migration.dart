import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/utils/logging/logger.dart';

class ContentVisibilityMigration {
  static final _db = FirebaseFirestore.instance;

  /// Migrate all existing Posts and Places to have isVisibleToUsers: true
  static Future<void> migrateAllContent() async {
    try {
      AppLoggerHelper.info('Starting content visibility migration...');

      // Migrate Posts
      await _migratePosts();

      // Migrate Places
      await _migratePlaces();

      AppLoggerHelper.info(
        'Content visibility migration completed successfully!',
      );
    } catch (e) {
      AppLoggerHelper.error('Content visibility migration failed: $e');
      rethrow;
    }
  }

  static Future<void> _migratePosts() async {
    try {
      AppLoggerHelper.info('Migrating Posts...');

      // Fetch all posts that don't have IsVisibleToUsers field
      final postsSnapshot = await _db.collection('Posts').get();

      if (postsSnapshot.docs.isEmpty) {
        AppLoggerHelper.info('No posts to migrate');
        return;
      }

      final batch = _db.batch();
      int count = 0;
      int batchCount = 0;

      for (var doc in postsSnapshot.docs) {
        final data = doc.data();

        // Only update if field doesn't exist or is null
        if (!data.containsKey('IsVisibleToUsers') ||
            data['IsVisibleToUsers'] == null) {
          batch.update(doc.reference, {
            'IsVisibleToUsers': true,
            'HiddenBy': null,
            'HiddenAt': null,
          });
          count++;
          batchCount++;
        }

        // Firestore batch limit is 500
        if (batchCount >= 500) {
          await batch.commit();
          AppLoggerHelper.info('Migrated $count posts so far...');
          batchCount = 0;
        }
      }

      if (batchCount > 0) {
        await batch.commit();
      }

      AppLoggerHelper.info('Posts migration completed! Total: $count posts');
    } catch (e) {
      AppLoggerHelper.error('Posts migration failed: $e');
      rethrow;
    }
  }

  static Future<void> _migratePlaces() async {
    try {
      AppLoggerHelper.info('Migrating Places...');

      // Fetch all places that don't have IsVisibleToUsers field
      final placesSnapshot = await _db.collection('Places').get();

      if (placesSnapshot.docs.isEmpty) {
        AppLoggerHelper.info('No places to migrate');
        return;
      }

      final batch = _db.batch();
      int count = 0;
      int batchCount = 0;

      for (var doc in placesSnapshot.docs) {
        final data = doc.data();

        // Only update if field doesn't exist or is null
        if (!data.containsKey('IsVisibleToUsers') ||
            data['IsVisibleToUsers'] == null) {
          batch.update(doc.reference, {
            'IsVisibleToUsers': true,
            'HiddenBy': null,
            'HiddenAt': null,
          });
          count++;
          batchCount++;
        }

        // Firestore batch limit is 500
        if (batchCount >= 500) {
          await batch.commit();
          AppLoggerHelper.info('Migrated $count places so far...');
          batchCount = 0;
        }
      }

      if (batchCount > 0) {
        await batch.commit();
      }

      AppLoggerHelper.info('Places migration completed! Total: $count places');
    } catch (e) {
      AppLoggerHelper.error('Places migration failed: $e');
      rethrow;
    }
  }

  /// Check migration status
  static Future<Map<String, int>> checkMigrationStatus() async {
    try {
      final postsSnapshot = await _db.collection('Posts').get();
      final placesSnapshot = await _db.collection('Places').get();

      int postsWithField = 0;
      int postsWithoutField = 0;
      int placesWithField = 0;
      int placesWithoutField = 0;

      for (var doc in postsSnapshot.docs) {
        if (doc.data().containsKey('IsVisibleToUsers')) {
          postsWithField++;
        } else {
          postsWithoutField++;
        }
      }

      for (var doc in placesSnapshot.docs) {
        if (doc.data().containsKey('IsVisibleToUsers')) {
          placesWithField++;
        } else {
          placesWithoutField++;
        }
      }

      return {
        'postsWithField': postsWithField,
        'postsWithoutField': postsWithoutField,
        'placesWithField': placesWithField,
        'placesWithoutField': placesWithoutField,
      };
    } catch (e) {
      AppLoggerHelper.error('Error checking migration status: $e');
      return {};
    }
  }
}
