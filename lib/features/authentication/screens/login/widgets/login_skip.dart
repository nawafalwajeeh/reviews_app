import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/features/admin/controllers/system_settings_controller.dart';

import '../../../../../utils/constants/sizes.dart';
// import '../../../../../utils/constants/text_strings.dart';
import '../../../../../utils/device/device_utility.dart';
import '../../../controllers/login/login_controller.dart';

class LoginSkip extends StatelessWidget {
  const LoginSkip({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize system settings controller
    final systemSettings = Get.put(SystemSettingsController());

    return Obx(() {
      // Only show skip button if anonymous login is allowed
      if (!systemSettings.settings.value.allowAnonymousLogin) {
        return const SizedBox.shrink();
      }

      return Positioned(
        top: AppDeviceUtils.getAppBarHeight(),
        right: AppSizes.defaultSpace,
        child: TextButton(
          onPressed: () => LoginController.instance.signInAnonymously(),
          // child: const Text(AppTexts.skip),
          child: Text(AppLocalizations.of(context).skip),
        ),
      );
    });
  }
}
