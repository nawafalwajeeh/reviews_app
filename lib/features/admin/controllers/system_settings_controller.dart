import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/features/admin/models/system_settings_model.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';

class SystemSettingsController extends GetxController {
  static SystemSettingsController get instance => Get.find();

  final _db = FirebaseFirestore.instance;
  final settings = SystemSettingsModel.defaultSettings.obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSettings();
  }

  /// Fetch system settings from Firestore
  Future<void> fetchSettings() async {
    try {
      isLoading.value = true;
      final doc = await _db.collection('SystemSettings').doc('app').get();

      if (doc.exists) {
        settings.value = SystemSettingsModel.fromJson(doc.data()!);
      } else {
        // Create default settings if not exists
        await _createDefaultSettings();
      }
    } catch (e) {
      AppLoggerHelper.error('Error fetching system settings: $e');
      // Use default settings on error
      settings.value = SystemSettingsModel.defaultSettings;
    } finally {
      isLoading.value = false;
    }
  }

  /// Create default settings in Firestore
  Future<void> _createDefaultSettings() async {
    try {
      final defaultSettings = SystemSettingsModel.defaultSettings;
      await _db
          .collection('SystemSettings')
          .doc('app')
          .set(defaultSettings.toJson());
      settings.value = defaultSettings;
    } catch (e) {
      AppLoggerHelper.error('Error creating default settings: $e');
    }
  }

  /// Toggle anonymous login
  Future<void> toggleAnonymousLogin(bool value) async {
    try {
      final userId = UserController.instance.user.value.id ?? 'system';
      final updatedSettings = settings.value.copyWith(
        allowAnonymousLogin: value,
        updatedAt: DateTime.now(),
        updatedBy: userId,
      );

      await _db
          .collection('SystemSettings')
          .doc('app')
          .update(updatedSettings.toJson());

      settings.value = updatedSettings;

      AppLoaders.successSnackBar(
        title: txt.success,
        message: value ? txt.anonymousLoginEnabled : txt.anonymousLoginDisabled,
      );

      // Pro Logging
      AppAuditService.instance.logSystemUpdate(
        txt.anonymousLoginStatusLog(value),
        metadata: {'allowAnonymousLogin': value},
      );
    } catch (e) {
      AppLoggerHelper.error('Error toggling anonymous login: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToUpdateSetting,
      );
    }
  }

  /// Toggle maintenance mode
  Future<void> toggleMaintenanceMode(bool value) async {
    try {
      final userId = UserController.instance.user.value.id ?? 'system';
      final updatedSettings = settings.value.copyWith(
        maintenanceMode: value,
        updatedAt: DateTime.now(),
        updatedBy: userId,
      );

      await _db
          .collection('SystemSettings')
          .doc('app')
          .update(updatedSettings.toJson());

      settings.value = updatedSettings;

      AppLoaders.successSnackBar(
        title: txt.success,
        message: value
            ? txt.maintenanceModeEnabled
            : txt.maintenanceModeDisabled,
      );

      // Pro Logging
      AppAuditService.instance.logSystemUpdate(
        txt.maintenanceModeStatusLog(value),
        metadata: {'maintenanceMode': value},
      );
    } catch (e) {
      AppLoggerHelper.error('Error toggling maintenance mode: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToUpdateSetting,
      );
    }
  }

  /// Update minimum app version
  Future<void> updateMinAppVersion(String version) async {
    try {
      final userId = UserController.instance.user.value.id ?? 'system';
      final updatedSettings = settings.value.copyWith(
        minAppVersion: version,
        updatedAt: DateTime.now(),
        updatedBy: userId,
      );

      await _db
          .collection('SystemSettings')
          .doc('app')
          .update(updatedSettings.toJson());

      settings.value = updatedSettings;

      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.minimumVersionUpdated.replaceAll('{version}', version),
      );

      // Pro Logging
      AppAuditService.instance.logSystemUpdate(
        txt.minAppVersionUpdatedLog(version),
        metadata: {'minAppVersion': version},
      );
    } catch (e) {
      AppLoggerHelper.error('Error updating min app version: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToUpdateVersion,
      );
    }
  }

  /// Toggle global content creation
  Future<void> toggleGlobalContentCreation(bool value) async {
    try {
      final userId = UserController.instance.user.value.id ?? 'system';
      final updatedSettings = settings.value.copyWith(
        globalContentCreationEnabled: value,
        updatedAt: DateTime.now(),
        updatedBy: userId,
      );

      await _db
          .collection('SystemSettings')
          .doc('app')
          .update(updatedSettings.toJson());

      settings.value = updatedSettings;

      AppLoaders.successSnackBar(
        title: txt.success,
        message: value
            ? txt.globalContentCreationEnabled
            : txt.globalContentCreationDisabled,
      );

      // Pro Logging
      AppAuditService.instance.logSystemUpdate(
        txt.globalContentStatusLog(value),
        metadata: {'globalContentCreationEnabled': value},
      );
    } catch (e) {
      AppLoggerHelper.error('Error toggling content creation: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToUpdateSetting,
      );
    }
  }

  /// Update numerical system setting
  Future<void> updateNumericSetting(String field, int value) async {
    try {
      final userId = UserController.instance.user.value.id ?? 'system';

      SystemSettingsModel updatedSettings;
      switch (field) {
        case 'maxPlaceImages':
          updatedSettings = settings.value.copyWith(maxPlaceImages: value);
          break;
        case 'maxPlaceVideos':
          updatedSettings = settings.value.copyWith(maxPlaceVideos: value);
          break;
        case 'maxPostImages':
          updatedSettings = settings.value.copyWith(maxPostImages: value);
          break;
        case 'maxPostVideos':
          updatedSettings = settings.value.copyWith(maxPostVideos: value);
          break;
        default:
          return;
      }

      updatedSettings = updatedSettings.copyWith(
        updatedAt: DateTime.now(),
        updatedBy: userId,
      );

      await _db
          .collection('SystemSettings')
          .doc('app')
          .update(updatedSettings.toJson());

      settings.value = updatedSettings;

      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.settingUpdatedSuccessfully,
      );

      // Pro Logging
      AppAuditService.instance.logSystemUpdate(
        txt.numericSettingUpdatedLog(field, value),
        metadata: {field: value},
      );
    } catch (e) {
      AppLoggerHelper.error('Error updating numeric setting: $e');
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToUpdateSetting,
      );
    }
  }
}
