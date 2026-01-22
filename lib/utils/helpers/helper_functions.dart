import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../features/personalization/controllers/settings_controller.dart';

class AppHelperFunctions {
  static Color? getColor(String value) {
    /// Define your product specific colors here and it will match the attribute colors and show specific 🟠🟡🟢🔵🟣🟤

    if (value == 'Green') {
      return Colors.green;
    } else if (value == 'Green') {
      return Colors.green;
    } else if (value == 'Red') {
      return Colors.red;
    } else if (value == 'Blue') {
      return Colors.blue;
    } else if (value == 'Pink') {
      return Colors.pink;
    } else if (value == 'Grey') {
      return Colors.grey;
    } else if (value == 'Purple') {
      return Colors.purple;
    } else if (value == 'Black') {
      return Colors.black;
    } else if (value == 'White') {
      return Colors.white;
    } else if (value == 'Yellow') {
      return Colors.yellow;
    } else if (value == 'Orange') {
      return Colors.deepOrange;
    } else if (value == 'Brown') {
      return Colors.brown;
    } else if (value == 'Teal') {
      return Colors.teal;
    } else if (value == 'Indigo') {
      return Colors.indigo;
    } else {
      return null;
    }
  }

  static void showSnackBar(String message) {
    ScaffoldMessenger.of(
      Get.context!,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  static void showAlert(String title, String message) {
    showDialog(
      context: Get.context!,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  static void navigateToScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) {
      return text;
    } else {
      return '${text.substring(0, maxLength)}...';
    }
  }

  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  static Size screenSize() {
    return MediaQuery.of(Get.context!).size;
  }

  static double screenHeight() {
    return MediaQuery.of(Get.context!).size.height;
  }

  static double screenWidth() {
    return MediaQuery.of(Get.context!).size.width;
  }

  static String getFormattedDate(
    DateTime date, {
    String format = 'dd MMM yyyy',
  }) {
    return DateFormat(format).format(date);
  }

  static List<T> removeDuplicates<T>(List<T> list) {
    return list.toSet().toList();
  }

  static List<Widget> wrapWidgets(
    List<Widget> widgets,
    int parentSize, {
    // send `false` to make it Column()
    bool parentIsRow = true,
  }) {
    final wrappedList = <Widget>[];
    for (var i = 0; i < widgets.length; i += parentSize) {
      final children = widgets.sublist(
        i,
        i + parentSize > widgets.length ? widgets.length : i + parentSize,
      );
      if (parentIsRow) {
        wrappedList.add(Row(children: children));
      } else {
        wrappedList.add(Column(children: children));
      }
    }
    return wrappedList;
  }

  static int? getImageQualitySize() {
    if (!Get.isRegistered<SettingsController>()) return null;
    final settingsController = SettingsController.instance;
    return settingsController.imageQualityValue.value
        ? null
        : 400; // null means full quality
  }

  static String timeAgo(DateTime dateTime) {
    return AppLocalizations.of(Get.context!).formatTimeAgo(dateTime);
  }

  static int calculateReadTime(String text) {
    final wordsPerMinute = 200;
    final words = text.split(' ').length;
    final readTime = (words / wordsPerMinute).ceil();
    return readTime < 1 ? 1 : readTime;
  }

  static void triggerHapticFeedback() {
    if (!Get.isRegistered<SettingsController>()) return;
    if (SettingsController.instance.hapticFeedbackValue.value) {
      HapticFeedback.lightImpact();
    }
  }

  /// -- Pro Developer Utilities: Debounce & Throttle --
  static final Map<String, Timer> _debouncers = {};

  static void debounce(
    String id,
    VoidCallback action, {
    Duration duration = const Duration(milliseconds: 500),
  }) {
    _debouncers[id]?.cancel();
    _debouncers[id] = Timer(duration, action);
  }

  static final Map<String, DateTime> _throttles = {};
  static void throttle(
    String id,
    VoidCallback action, {
    Duration duration = const Duration(seconds: 1),
  }) {
    final now = DateTime.now();
    if (_throttles[id] == null || now.difference(_throttles[id]!) > duration) {
      _throttles[id] = now;
      action();
    }
  }
}
