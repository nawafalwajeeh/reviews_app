import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../common/widgets/image_text_widgets/vertical_image_text.dart';
import '../../../../../common/widgets/shimmers/circular_creator_shimmer.dart';
import '../../../controllers/creators_controller.dart';
import '../../creator/creator_details.dart';

class HomeCreators extends StatelessWidget {
  const HomeCreators({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = CreatorsController.instance;

    return Obx(() {
      if (controller.isLoading.value) {
        return const CircularCreatorShimmer();
      }

      if (controller.allCreators.isEmpty) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        height: 80,
        child: ListView.builder(
          itemCount: controller.allCreators.length,
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          itemBuilder: (_, index) {
            final creator = controller.allCreators[index];
            // Badge for top creators (top 3 or those in topCreators list)
            final isTopMaker =
                index < 3 ||
                controller.topCreators.any((tc) => tc.id == creator.id);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                AppVerticalImageText(
                  isNetworkImage: true,
                  image: creator.profilePicture,
                  title: creator.fullName,
                  onTap: () =>
                      Get.to(() => CreatorDetailsScreen(creator: creator)),
                ),
                if (isTopMaker)
                  Positioned(
                    top: 0,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.amber,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.star,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      );
    });
  }
}
