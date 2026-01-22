import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// One-time migration script to fix hasCreatedPlaces field
/// Run this once to update all existing users who have created places
class CreatorMigrationScript {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Fix all users who have created places but don't have hasCreatedPlaces flag
  static Future<void> fixCreatorFlags() async {
    try {
      debugPrint('🔧 Starting Creator Migration...');

      // 1. Get all places
      final placesSnapshot = await _db.collection('Places').get();
      debugPrint('📊 Found ${placesSnapshot.docs.length} places');

      // 2. Get unique creator IDs
      final Set<String> creatorIds = {};
      for (var doc in placesSnapshot.docs) {
        final creatorId = doc.data()['CreatorId'] as String?;
        if (creatorId != null && creatorId.isNotEmpty) {
          creatorIds.add(creatorId);
        }
      }

      debugPrint('👥 Found ${creatorIds.length} unique creators');

      // 3. Update each creator's hasCreatedPlaces flag
      int updated = 0;
      for (String creatorId in creatorIds) {
        try {
          await _db.collection('Users').doc(creatorId).update({
            'hasCreatedPlaces': true,
          });
          updated++;
        } catch (e) {
          debugPrint('⚠️ Failed to update user $creatorId: $e');
        }
      }

      debugPrint('✅ Migration complete! Updated $updated users');
    } catch (e) {
      debugPrint('❌ Migration failed: $e');
    }
  }
}
