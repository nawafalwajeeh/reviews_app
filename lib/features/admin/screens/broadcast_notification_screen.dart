import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/features/review/controllers/notification_controller.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BroadcastNotificationScreen extends StatefulWidget {
  const BroadcastNotificationScreen({super.key});

  @override
  State<BroadcastNotificationScreen> createState() =>
      _BroadcastNotificationScreenState();
}

class _BroadcastNotificationScreenState
    extends State<BroadcastNotificationScreen> {
  final titleController = TextEditingController();
  final messageController = TextEditingController();
  bool isLoading = false;
  bool showRecipientList = false;
  final List<UserModel> previewUsers = [];
  int totalRecipients = 0;

  @override
  void initState() {
    super.initState();
    _loadPreviewData();
  }

  Future<void> _loadPreviewData() async {
    final count = await _fetchRecipientCount();
    // Fetch top 5 for preview
    final snapshot = await FirebaseFirestore.instance
        .collection('Users')
        .where('Email', isNotEqualTo: '')
        .limit(5)
        .get();

    if (mounted) {
      setState(() {
        totalRecipients = count;
        previewUsers.clear();
        previewUsers.addAll(
          snapshot.docs.map((doc) => UserModel.fromSnapshot(doc)),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(loc.broadcastNotification),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          children: [
            const Icon(
              Iconsax.notification_bing5,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),

            // Recipient Stats & Preview (Pro Upgrade)
            GestureDetector(
              onTap: () =>
                  setState(() => showRecipientList = !showRecipientList),
              child: Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Iconsax.people, color: Colors.blue),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.notificationsSent(totalRecipients),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              loc.verifiedActiveUsersOnly,
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Icon(
                          showRecipientList
                              ? Iconsax.arrow_up_1
                              : Iconsax.arrow_down_1,
                          size: 16,
                          color: Colors.blue,
                        ),
                      ],
                    ),
                    if (previewUsers.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 35,
                        child: Stack(
                          children: List.generate(
                            previewUsers.length > 5 ? 6 : previewUsers.length,
                            (index) {
                              if (index == 5) {
                                return Positioned(
                                  left: index * 25.0,
                                  child: CircleAvatar(
                                    radius: 17,
                                    backgroundColor: Colors.blue.shade200,
                                    child: const Text(
                                      "+",
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                );
                              }
                              final user = previewUsers[index];
                              return Positioned(
                                left: index * 25.0,
                                child: CircleAvatar(
                                  radius: 17,
                                  backgroundColor: Colors.white,
                                  backgroundImage:
                                      user.profilePicture.isNotEmpty
                                      ? CachedNetworkImageProvider(
                                          user.profilePicture,
                                        )
                                      : null,
                                  child: user.profilePicture.isEmpty
                                      ? const Icon(Iconsax.user, size: 14)
                                      : null,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Animated Recipient List
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: showRecipientList ? 200 : 0,
              child: showRecipientList
                  ? FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      future: FirebaseFirestore.instance
                          .collection('Users')
                          .where('Email', isNotEqualTo: '')
                          .limit(20)
                          .get(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox();
                        final users = snapshot.data!.docs
                            .map((doc) => UserModel.fromSnapshot(doc))
                            .toList();
                        return ListView.builder(
                          shrinkWrap: true,
                          itemCount: users.length,
                          padding: const EdgeInsets.only(top: 10),
                          itemBuilder: (context, index) {
                            final user = users[index];
                            return ListTile(
                              leading: CircleAvatar(
                                radius: 15,
                                backgroundImage: user.profilePicture.isNotEmpty
                                    ? CachedNetworkImageProvider(
                                        user.profilePicture,
                                      )
                                    : null,
                                child: user.profilePicture.isEmpty
                                    ? const Icon(Iconsax.user, size: 12)
                                    : null,
                              ),
                              title: Text(
                                user.fullName,
                                style: const TextStyle(fontSize: 12),
                              ),
                              subtitle: Text(
                                user.email,
                                style: const TextStyle(fontSize: 10),
                              ),
                              dense: true,
                            );
                          },
                        );
                      },
                    )
                  : const SizedBox(),
            ),

            const SizedBox(height: AppSizes.spaceBtwSections),

            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: loc.notificationTitle,
                hintText: loc.systemUpdateExample,
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwInputFields),

            TextField(
              controller: messageController,
              maxLines: 5,
              decoration: InputDecoration(
                // labelText: loc.warningMessage,
                labelText: loc.message,
                hintText: loc.writeMessage,
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : _sendBroadcast,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(loc.sendToAll),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<int> _fetchRecipientCount() async {
    final usersSnapshot = await FirebaseFirestore.instance
        .collection('Users')
        .where('Email', isNotEqualTo: '')
        .count()
        .get();
    return usersSnapshot.count ?? 0;
  }

  void _sendBroadcast() async {
    final loc = AppLocalizations.of(context);

    if (titleController.text.isEmpty || messageController.text.isEmpty) {
      AppLoaders.warningSnackBar(
        title: loc.warning,
        message: loc.messageRequired,
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final notificationController = Get.put(NotificationController());

      // Get all active users (those with emails and not guests)
      final usersSnapshot = await FirebaseFirestore.instance
          .collection('Users')
          .where('Email', isNotEqualTo: '')
          .get();

      final targets = usersSnapshot.docs.where((doc) {
        final email = doc.data()['Email']?.toString() ?? '';
        return email.isNotEmpty && !email.toLowerCase().contains('guest');
      }).toList();

      if (targets.isEmpty) {
        AppLoaders.warningSnackBar(
          title: loc.warning,
          message: loc.selectRecipients,
        );
        setState(() => isLoading = false);
        return;
      }

      // Send to all users through the server in chunks
      int successCount = 0;
      const chunkSize = 20;

      for (var i = 0; i < targets.length; i += chunkSize) {
        final end = (i + chunkSize < targets.length)
            ? i + chunkSize
            : targets.length;
        final chunk = targets.sublist(i, end);

        final futures = chunk.map((userDoc) {
          return notificationController.sendNotification(
            toUserId: userDoc.id,
            type: 'admin_broadcast',
            title: titleController.text.trim(),
            body: messageController.text.trim(),
            senderName: loc.adminTeam,
            extraData: {
              'click_action': 'FLUTTER_NOTIFICATION_CLICK',
              'adminSource': 'broadcast_screen',
            },
          );
        });

        final results = await Future.wait(futures);
        successCount += results.where((success) => success).length;
      }

      AppLoaders.successSnackBar(
        title: loc.success,
        message: '${loc.notificationsSent(successCount)}/${targets.length}',
      );
      Get.back();
    } catch (e) {
      AppLoaders.errorSnackBar(title: loc.error, message: e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }
}
