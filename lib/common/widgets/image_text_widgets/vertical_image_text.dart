import 'package:flutter/material.dart';
import 'package:reviews_app/common/widgets/images/circular_image.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

class AppVerticalImageText extends StatelessWidget {
  const AppVerticalImageText({
    super.key,
    required this.image,
    required this.title,
    this.textColor = AppColors.white,
    this.backgroundColor,
    this.isNetworkImage = false,
    this.onTap,
  });

  final String image, title;
  final Color textColor;
  final Color? backgroundColor;
  final bool isNetworkImage;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final _ = AppHelperFunctions.isDarkMode(context);

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.only(right: AppSizes.spaceBtwItems),
        child: Column(
          children: [
            /// Circular Icon or Image
            AppCircularImage(
              image: image,
              // fit: BoxFit.fitWidth,
              fit: BoxFit.cover,
              // padding: AppSizes.sm * 1.4,
              padding: 1,
              isNetworkImage: isNetworkImage,
              backgroundColor: backgroundColor,
              // overlayColor: dark ? AppColors.light : AppColors.dark,
            ),

            /// Text
            const SizedBox(height: AppSizes.spaceBtwItems / 2),
            SizedBox(
              width: 55,
              height: 15,
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: true,
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.apply(color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
