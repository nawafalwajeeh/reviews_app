import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsController extends GetxController {
  static SettingsController get instance => Get.find();

  /// Variables
  final Rx<ThemeMode> _themeMode = ThemeMode.system.obs;
  final _storage = GetStorage();

  final recommendationValue = false.obs;
  final imageQualityValue = false.obs;
  final safeResultsValue = false.obs;
  final hapticFeedbackValue = true.obs; // Defaults to true

  // Notification Settings
  final enableNotifications = true.obs; // Master Switch
  final enableReviewNotifications = true.obs;
  final enableLikeNotifications = true.obs;
  final enableCommentNotifications = true.obs;
  final enableFollowerNotifications = true.obs;
  final enableMessageNotifications = true.obs;
  final enablePlaceNotifications = true.obs;
  final enableSystemNotifications = true.obs;

  /// get themeMode value
  ThemeMode get themeMode => _themeMode.value;

  /// read themeMode once the [SettingsController] has been injected
  @override
  void onInit() {
    super.onInit();
    _loadTheme();
    _loadSettings();
  }

  void _loadSettings() {
    recommendationValue.value = _storage.read('recommendationValue') ?? true;
    imageQualityValue.value = _storage.read('imageQualityValue') ?? true;
    safeResultsValue.value = _storage.read('safeResultsValue') ?? true;
    hapticFeedbackValue.value = _storage.read('hapticFeedbackValue') ?? true;

    // Load Notification Settings
    enableNotifications.value = _storage.read('enableNotifications') ?? true;
    enableReviewNotifications.value =
        _storage.read('enableReviewNotifications') ?? true;
    enableLikeNotifications.value =
        _storage.read('enableLikeNotifications') ?? true;
    enableCommentNotifications.value =
        _storage.read('enableCommentNotifications') ?? true;
    enableFollowerNotifications.value =
        _storage.read('enableFollowerNotifications') ?? true;
    enableMessageNotifications.value =
        _storage.read('enableMessageNotifications') ?? true;
    enablePlaceNotifications.value =
        _storage.read('enablePlaceNotifications') ?? true;
    enableSystemNotifications.value =
        _storage.read('enableSystemNotifications') ?? true;
  }

  void toggleRecommendation(bool value) async {
    recommendationValue.value = value;
    await _storage.write('recommendationValue', value);
  }

  void toggleImageQuality(bool value) async {
    imageQualityValue.value = value;
    await _storage.write('imageQualityValue', value);
  }

  void toggleSafeResults(bool value) async {
    safeResultsValue.value = value;
    await _storage.write('safeResultsValue', value);
  }

  void toggleHapticFeedback(bool value) async {
    hapticFeedbackValue.value = value;
    await _storage.write('hapticFeedbackValue', value);
  }

  // --- Notification Toggles ---

  void toggleMasterNotifications(bool value) async {
    enableNotifications.value = value;
    await _storage.write('enableNotifications', value);
  }

  void toggleReviewNotifications(bool value) async {
    enableReviewNotifications.value = value;
    await _storage.write('enableReviewNotifications', value);
  }

  void toggleLikeNotifications(bool value) async {
    enableLikeNotifications.value = value;
    await _storage.write('enableLikeNotifications', value);
  }

  void toggleCommentNotifications(bool value) async {
    enableCommentNotifications.value = value;
    await _storage.write('enableCommentNotifications', value);
  }

  void toggleFollowerNotifications(bool value) async {
    enableFollowerNotifications.value = value;
    await _storage.write('enableFollowerNotifications', value);
  }

  void toggleMessageNotifications(bool value) async {
    enableMessageNotifications.value = value;
    await _storage.write('enableMessageNotifications', value);
  }

  void togglePlaceNotifications(bool value) async {
    enablePlaceNotifications.value = value;
    await _storage.write('enablePlaceNotifications', value);
  }

  void toggleSystemNotifications(bool value) async {
    enableSystemNotifications.value = value;
    await _storage.write('enableSystemNotifications', value);
  }

  /// read themeMode from local storage and assign it to [_themeMode.value]
  void _loadTheme() {
    // Read the value, which can be null on the first launch.
    final themeString = _storage.read('themeMode') ?? '';
    // Use a conditional check to handle the case where the value is null.
    if (themeString.isNotEmpty) {
      _themeMode.value = ThemeMode.values.firstWhere(
        (e) => e.toString() == themeString,
        orElse: () => ThemeMode.system,
      );
    } else {
      // If the value is null, use the default system theme.
      _themeMode.value = ThemeMode.system;
    }
  }

  /// change themeMode and write the value to the local storage
  void toggleTheme(ThemeMode mode) async {
    if (mode != _themeMode.value) {
      _themeMode.value = mode;
      await _storage.write('themeMode', _themeMode.value.toString());
      Get.changeThemeMode(_themeMode.value);
    }
  }
}

//----------------------------------------
/*
 --is working based on bool values--
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class SettingsController extends GetxController {
  static SettingsController get instance => Get.find();

  /// Variables
  final RxBool _themeMode = false.obs;
  final _storage = GetStorage();

  /// get themeMode value
  bool get themeMode => _themeMode.value;

  /// read themeMode onApp launch
  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  /// read themeMode from local storage and assign it to [themeMode]
  void _loadTheme() async {
    final isDarkMode = await _storage.read('darkMode') ?? false;
    _themeMode.value = isDarkMode;
  }

  /// change themeMode and write to the local storage
  void toggleTheme(bool value) async {
    _themeMode.value = value;
    await _storage.write('darkMode', _themeMode.value);
  }
}
*/
