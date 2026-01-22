import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:reviews_app/utils/constants/colors.dart';

class PlaceImageContainer extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final bool darkMode;

  const PlaceImageContainer({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.darkMode,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: darkMode ? AppColors.darkGrey : AppColors.lightGrey,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          children: [
            // Background color
            Container(
              color: darkMode ? AppColors.darkGrey : AppColors.lightGrey,
            ),
            
            // Image
            Positioned.fill(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                alignment: Alignment.center,
                placeholder: (context, url) => Container(
                  color: darkMode ? AppColors.darkGrey : AppColors.lightGrey,
                ),
                errorWidget: (context, url, error) => Container(
                  color: darkMode ? AppColors.darkGrey : AppColors.lightGrey,
                  child: const Icon(
                    Icons.image,
                    color: Colors.white60,
                    size: 40,
                  ),
                ),
                imageBuilder: (context, imageProvider) => Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}