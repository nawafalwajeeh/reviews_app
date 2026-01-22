import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/common/widgets/post/post_card.dart';
import '../../../controllers/post_controller.dart';

class HomePosts extends StatelessWidget {
  const HomePosts({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = PostController.instance;

    return Obx(() {
      final posts = controller.topPosts;

      if (posts.isEmpty) {
        return const SizedBox.shrink();
      }

      return SizedBox(
        height: 500, // Height for PostCard in horizontal list
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          itemCount: posts.length,
          padding: EdgeInsets.zero,
          clipBehavior: Clip.none,
          itemBuilder: (context, index) {
            final post = posts[index];
            return Container(
              width: MediaQuery.of(context).size.width * 0.85,
              margin: const EdgeInsets.only(right: AppSizes.spaceBtwItems),
              child: PostCard(post: post),
            );
          },
        ),
      );
    });
  }
}
