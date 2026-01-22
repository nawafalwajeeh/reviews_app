import 'package:flutter/material.dart';
import '../../../utils/constants/sizes.dart';
import 'shimmer_effect.dart';

class CircularCreatorShimmer extends StatelessWidget {
  const CircularCreatorShimmer({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 80,
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: itemCount,
        scrollDirection: Axis.horizontal,
        separatorBuilder: (_, _) =>
            const SizedBox(width: AppSizes.spaceBtwItems),
        itemBuilder: (context, index) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Image
            AppShimmerEffect(width: 55, height: 55, radius: 55),
            SizedBox(height: AppSizes.spaceBtwItems / 2),

            /// Text
            AppShimmerEffect(width: 55, height: 8),
          ],
        ),
      ),
    );
  }
}
