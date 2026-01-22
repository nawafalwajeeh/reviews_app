import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/icons/circular_icon.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/device/device_utility.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

import '../../../data/services/localization/localization_service.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.showBackArrow = false,
    this.centerTitle = false,
    this.bottom, this.title, this.leadingIcon, this.actions, this.leadingOnPressed,
  });

  final Widget? title;
  final bool showBackArrow;
  final IconData? leadingIcon;
  final List<Widget>? actions;
  final VoidCallback? leadingOnPressed;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context) {
    final localizationService = LocalizationService.instance;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
      child: AppBar(
        title: title,
        centerTitle: centerTitle,
        automaticallyImplyLeading: false,
        leading: showBackArrow
            ? IconButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: AppCircularIcon(
                  icon: localizationService.isRTL()
                      ? Iconsax.arrow_right
                      : Iconsax.arrow_left,
                  color: AppHelperFunctions.isDarkMode(context)
                      ? AppColors.white
                      : AppColors.dark,
                ),
              )
            : leadingIcon != null
            ? IconButton(
                onPressed: leadingOnPressed,
                icon: Icon(
                  leadingIcon,
                  color: AppHelperFunctions.isDarkMode(context)
                      ? AppColors.white
                      : AppColors.dark,
                ),
              )
            : null,
        actions: actions,
        bottom: bottom,
      ),
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
    AppDeviceUtils.getAppBarHeight() + (bottom?.preferredSize.height ?? 0),
  );
}
