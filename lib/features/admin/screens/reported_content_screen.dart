import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/data/repositories/place/place_repository.dart';
import 'package:reviews_app/data/repositories/post/post_repository.dart';
import 'package:reviews_app/data/repositories/report/report_repository.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/features/review/controllers/post_controller.dart';
import 'package:reviews_app/features/review/screens/place_details/place_details.dart';
import 'package:reviews_app/features/review/screens/posts/widgets/post_detail_sheet.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/features/admin/screens/widgets/report_card.dart';

class ReportedContentScreen extends StatefulWidget {
  const ReportedContentScreen({super.key});

  @override
  State<ReportedContentScreen> createState() => _ReportedContentScreenState();
}

class _ReportedContentScreenState extends State<ReportedContentScreen> {
  late Future<List<Map<String, dynamic>>> _reportsFuture;
  final _reportRepo = Get.put(ReportRepository());

  @override
  void initState() {
    super.initState();
    _refreshReports();
  }

  void _refreshReports() {
    setState(() {
      _reportsFuture = _reportRepo.fetchReportedContent();
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(loc.reportedContent),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.refresh),
            onPressed: _refreshReports,
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reportsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(loc.errorLoading));
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Iconsax.tick_circle,
                    size: 80,
                    color: Colors.green,
                  ),
                  const SizedBox(height: AppSizes.md),
                  Text(
                    loc.noReportedContent,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            );
          }

          final items = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(AppSizes.defaultSpace),
            itemCount: items.length,
            separatorBuilder: (_, _) =>
                const SizedBox(height: AppSizes.spaceBtwItems),
            itemBuilder: (context, index) {
              final item = items[index];
              final data = item['data'] as Map<String, dynamic>;
              final type = item['type'];
              final reportCount = item['reportCount'];
              final isHidden = item['isHidden'] == true;
              final id = item['id'];

              return ReportCard(
                data: data,
                type: type,
                reportCount: reportCount,
                isHidden: isHidden,
                onReject: () async {
                  await _reportRepo.forgiveContent(
                    // type == 'Place' ? 'Places' : 'Posts',
                    type == 'Place' ? txt.places :  txt.posts,
                    id,
                  );
                  AppLoaders.successSnackBar(
                    title: loc.reportsCleared,
                    message: loc.reportsClearedMessage,
                  );
                  _refreshReports();
                },
                onUnhide: () async {
                  await _reportRepo.forgiveContent(
                    // type == 'Place' ? 'Places' : 'Posts',
                      type == 'Place' ? txt.places :  txt.posts,
                    id,
                  );
                  AppLoaders.successSnackBar(
                    title: loc.success,
                    message: loc.contentRestored,
                  );
                  _refreshReports();
                },
                onHide: () async {
                  await _reportRepo.hideContent(
                    // type == 'Place' ? 'Places' : 'Posts',
                      type == 'Place' ? txt.places :  txt.posts,
                    id,
                  );
                  AppLoaders.successSnackBar(
                    title: loc.success,
                    message: loc.contentHidden,
                  );
                  _refreshReports();
                },
                onDelete: () {
                  Get.defaultDialog(
                    title: loc.deletePermanently,
                    middleText: loc.reallyDeleteContent,
                    confirmTextColor: Colors.white,
                    onConfirm: () async {
                      await _reportRepo.deleteContent(
                        // type == 'Place' ? 'Places' : 'Posts',
                          type == 'Place' ? txt.places :  txt.posts,
                        id,
                        ownerId: data['UserId'] ?? data['userId'],
                      );

                      // Cleanup local lists
                      if (type == 'Place') {
                        final placeController = PlaceController.instance;
                        placeController.places.removeWhere((p) => p.id == id);
                        placeController.featuredPlaces.removeWhere(
                          (p) => p.id == id,
                        );
                      }

                      Get.back();
                      AppLoaders.successSnackBar(
                        title: loc.deleted,
                        message: loc.contentDeleted,
                      );
                      _refreshReports();
                    },
                  );
                },
                onWarning: () => _showWarningDialog(context, _reportRepo, item),
                onViewDetails: () async {
                  if (type == 'Place') {
                    final placeRepo = Get.put(PlaceRepository());
                    final place = await placeRepo.getPlaceById(id);
                    if (place != null) {
                      Get.to(() => PlaceDetailsScreen(place: place));
                    } else {
                      AppLoaders.errorSnackBar(
                        title: loc.error,
                        message: loc.noPlaceFound,
                      );
                    }
                  } else {
                    final postRepo = Get.put(PostRepository());
                    final post = await postRepo.getPostById(id);
                    if (post != null) {
                      final postController = Get.put(PostController());
                      Get.to(
                        () => Scaffold(
                          backgroundColor: Colors.black,
                          body: PostDetailSheet(
                            post: post,
                            controller: postController,
                          ),
                        ),
                      );
                    } else {
                      AppLoaders.errorSnackBar(
                        title: loc.error,
                        message: loc.noPostFound,
                      );
                    }
                  }
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showWarningDialog(
    BuildContext context,
    ReportRepository repo,
    Map<String, dynamic> item,
  ) {
    final textController = TextEditingController();
    Get.defaultDialog(
      title: txt.sendWarning,
      content: TextField(
        controller: textController,
        decoration: InputDecoration(hintText: txt.warningMessageHint),
      ),
      confirm: ElevatedButton(
        onPressed: () async {
          await repo.sendWarning(
            item['data']['UserId'] ?? item['data']['userId'],
            textController.text,
          );
          Get.back();
          AppLoaders.successSnackBar(title: txt.sent, message: txt.warningSent);
        },
        child: Text(txt.send),
      ),
    );
  }
}
