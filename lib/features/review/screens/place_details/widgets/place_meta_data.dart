import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/texts/category_name_text.dart';
import 'package:reviews_app/data/repositories/authentication/authentication_repository.dart';
import 'package:reviews_app/data/repositories/place/place_repository.dart';
import 'package:reviews_app/features/personalization/models/user_model.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/review/controllers/creators_controller.dart';
import 'package:reviews_app/features/review/screens/creator/creator_details.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:reviews_app/features/review/controllers/place_controller.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import '../../../../../common/widgets/dialogs/report_content_dialog.dart';
import '../../../../../common/widgets/list_tiles/place_meta_data_tile.dart';
import '../../../../personalization/controllers/user_controller.dart';
import '../../../controllers/place_users_controller.dart';
import '../../../models/place_model.dart';
import '../../map/place_map.dart';
import '../../place/edit_place.dart';

class PlaceMetadata extends StatelessWidget {
  const PlaceMetadata({super.key, required this.place});
  final PlaceModel place;

  @override
  Widget build(BuildContext context) {
    final placeController = PlaceController.instance;
    final appLocalizations = AppLocalizations.of(context);
    final _ = PlaceController.instance;
    final isDark = AppHelperFunctions.isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildCreatorRow(context, isDark),
        const SizedBox(height: AppSizes.spaceBtwItems),
        _buildStatsChips(context, isDark, placeController),
        const SizedBox(height: AppSizes.spaceBtwItems),

        // Title
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              place.title,
              style: Theme.of(context).textTheme.headlineMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              onSelected: (value) async {
                final userController = UserController.instance;
                switch (value) {
                  case 'edit':
                    Get.to(() => EditPlaceScreen(place: place));
                    break;
                  case 'delete':
                    final controller = Get.put(PlaceController());
                    controller.deletePlace(place);
                    break;
                  case 'report':
                    await Get.bottomSheet(
                      ReportContentDialog(
                        contentId: place.id,
                        contentType: 'place',
                      ),
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                    );
                    break;
                  case 'block':
                    if (userController.isAuthenticatedAndProceed(context)) {
                      await userController.blockUser(place.userId);
                    }
                    break;
                }
              },
              itemBuilder: (BuildContext context) {
                final isOwner =
                    place.userId == AuthenticationRepository.instance.getUserID;
                final localizations = AppLocalizations.of(context);

                if (isOwner || UserController.instance.user.value.isAdmin) {
                  return [
                    if (isOwner) // Only owner can edit for now, or admin too if desired (but stick to delete as requested)
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 18),
                            const SizedBox(width: 8),
                            Text(localizations.edit),
                          ],
                        ),
                      ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete, color: Colors.red, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            localizations.delete,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                  ];
                } else {
                  return [
                    PopupMenuItem(
                      value: 'report',
                      child: Row(
                        children: [
                          const Icon(
                            Icons.flag_rounded,
                            color: Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(localizations.reportPlace),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'block',
                      child: Row(
                        children: [
                          const Icon(
                            Icons.block_rounded,
                            color: Colors.red,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(localizations.blockUser),
                        ],
                      ),
                    ),
                  ];
                }
              },
            ),
          ],
        ),
        const SizedBox(height: AppSizes.sm),

        // Category Tag
        CategoryNameText(categoryId: place.categoryId),

        const SizedBox(height: AppSizes.spaceBtwItems),

        // Location
        PlaceDetailsMetadataTile(
          text: place.address.toString(),
          icon: Iconsax.location,
          showTrailing: true,
          trailingIcon: Icons.map_outlined, // Add map icon
          onTap: () => _showOnMap(place), // Make it clickable
          textStyle: TextStyle(
            color: Colors.blue,
            //   decoration: TextDecoration.underline,
          ),
        ),

        const SizedBox(height: AppSizes.spaceBtwItems),

        // Phone Number - Now clickable
        if (place.phoneNumber?.isNotEmpty ?? false)
          Column(
            children: [
              PlaceDetailsMetadataTile(
                text: place.phoneNumber ?? '',
                icon: Iconsax.mobile,
                textStyle: TextStyle(color: Colors.blue),
                showTrailing: true,
                trailingIcon: Icons.phone_outlined,
                onTap: () => _launchPhone(context, place.phoneNumber!),
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
            ],
          ),

        // Date - Formatted without time
        PlaceDetailsMetadataTile(
          text: _formatDate(place.dateAdded, appLocalizations),
          icon: Iconsax.calendar,
        ),
        if (place.websiteUrl != null && place.websiteUrl!.isNotEmpty) ...[
          const SizedBox(height: AppSizes.spaceBtwItems),

          // Website URL - Clickable link
          PlaceDetailsMetadataTile(
            text: _formatWebsiteUrl(place.websiteUrl ?? ''),
            icon: Iconsax.global,
            showTrailing: true,
            trailingIcon: Iconsax.export_1,
            onTap: () =>
                _launchWebsite(place.websiteUrl ?? '', appLocalizations),
            textStyle: TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _showOnMap(PlaceModel place) async {
    try {
      // Navigate to the map screen and pass the place to be highlighted
      Get.to(
        () => PlacesMapScreen(
          isPickerMode: false,
          showBackButton:
              true, // Show back button when coming from place details
          initialPlace: place, // Pass the place to be highlighted
        ),
        transition: Transition.cupertino,
        duration: const Duration(milliseconds: 300),
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: '${txt.cannotOpenLink}: $e',
      );
    }
  }

  Future<void> _launchPhone(BuildContext context, String phoneNumber) async {
    final appLocalizations = AppLocalizations.of(context);

    try {
      await Get.dialog(
        Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Icon(Icons.phone_rounded, size: 48, color: Colors.blue),
                const SizedBox(height: 16),
                Text(
                  appLocalizations.contactOptions,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  phoneNumber,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  appLocalizations.chooseHowToContact,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),

                // Call Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      _makePhoneCall(phoneNumber, appLocalizations);
                    },
                    icon: const Icon(Icons.call),
                    label: Text(appLocalizations.call),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // WhatsApp Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.back();
                      _openWhatsApp(phoneNumber, appLocalizations);
                    },
                    icon: const Icon(Icons.chat, color: Colors.white),
                    label: Text(
                      appLocalizations.whatsApp,
                      style: const TextStyle(color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Message Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Get.back();
                      _sendSMS(context, phoneNumber, appLocalizations);
                    },
                    icon: const Icon(Icons.message),
                    label: Text(appLocalizations.message),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Cancel Button
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(appLocalizations.cancel),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: appLocalizations.ohSnap,
        message: '${appLocalizations.failedToLaunchPhoneOptions}: $e',
      );
    }
  }

  Future<void> _makePhoneCall(
    String phoneNumber,
    AppLocalizations appLocalizations,
  ) async {
    try {
      final url = Uri.parse('tel:$phoneNumber');
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        AppLoaders.warningSnackBar(
          title: appLocalizations.ohSnap,
          message: '${appLocalizations.couldNotMakeCall} $phoneNumber',
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: appLocalizations.ohSnap,
        message: '${appLocalizations.failedToMakeCall}: $e',
      );
    }
  }

  Future<void> _openWhatsApp(
    String phoneNumber,
    AppLocalizations appLocalizations,
  ) async {
    try {
      final url = Uri.parse('https://wa.me/$phoneNumber');
      if (await canLaunchUrl(url)) {
        await launchUrl(url);
      } else {
        AppLoaders.warningSnackBar(
          title: appLocalizations.ohSnap,
          message: appLocalizations.whatsAppNotInstalled,
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: appLocalizations.ohSnap,
        message: '${appLocalizations.failedToOpenWhatsApp}: $e',
      );
    }
  }

  Future<void> _sendSMS(
    BuildContext context,
    String phoneNumber,
    AppLocalizations appLocalizations,
  ) async {
    try {
      final smsUris = [
        Uri.parse('sms:$phoneNumber'),
        Uri.parse('sms:$phoneNumber?body='),
        Uri.parse('smsto:$phoneNumber'),
      ];

      bool launchedSuccessfully = false;

      for (final uri in smsUris) {
        try {
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
            launchedSuccessfully = true;
            break;
          }
        } catch (e) {
          continue;
        }
      }

      if (!launchedSuccessfully) {
        await _showNoSmsAppDialog(context, phoneNumber, appLocalizations);
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: appLocalizations.messageFailed,
        message:
            '${appLocalizations.couldNotOpenMessagingApp}: ${e.toString()}',
      );
    }
  }

  Future<void> _showNoSmsAppDialog(
    BuildContext context,
    String phoneNumber,
    AppLocalizations appLocalizations,
  ) async {
    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 10,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header with icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.message_outlined,
                  size: 40,
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 20),

              // Title
              Text(
                appLocalizations.noMessagingApp,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
              const SizedBox(height: 12),

              // Description
              Text(
                appLocalizations.couldNotFindMessagingApp,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),

              // Option 1: Install SMS App
              _buildOptionCard(
                context,
                icon: Icons.download_rounded,
                title: appLocalizations.installMessagingApp,
                subtitle: appLocalizations.getMessagingAppFromPlayStore,
                color: Colors.blue,
                onTap: () {
                  Get.back();
                  _openPlayStoreForSmsApps(appLocalizations);
                },
              ),
              const SizedBox(height: 12),

              // Option 2: Use WhatsApp
              _buildOptionCard(
                context,
                icon: Icons.chat_rounded,
                title: appLocalizations.useWhatsApp,
                subtitle: appLocalizations.sendMessageViaWhatsApp,
                color: Colors.green,
                onTap: () {
                  Get.back();
                  _openWhatsApp(phoneNumber, appLocalizations);
                },
              ),
              const SizedBox(height: 12),

              // Option 3: Copy Number
              _buildOptionCard(
                context,
                icon: Icons.content_copy_rounded,
                title: appLocalizations.copyNumber,
                subtitle: appLocalizations.copyPhoneNumberToClipboard,
                color: Colors.orange,
                onTap: () {
                  Get.back();
                  _copyPhoneNumber(phoneNumber, appLocalizations);
                },
              ),
              const SizedBox(height: 24),

              // Cancel Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Get.back(),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: Colors.grey[300]!),
                  ),
                  child: Text(
                    appLocalizations.cancel,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),

              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Arrow icon
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyPhoneNumber(
    String phoneNumber,
    AppLocalizations appLocalizations,
  ) async {
    try {
      await Clipboard.setData(ClipboardData(text: phoneNumber));
      AppLoaders.successSnackBar(
        title: appLocalizations.copied,
        message: appLocalizations.copyPhoneNumberToClipboard,
      );
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: appLocalizations.copyFailed,
        message: appLocalizations.couldNotCopyPhoneNumber,
      );
    }
  }

  Future<void> _openPlayStoreForSmsApps(
    AppLocalizations appLocalizations,
  ) async {
    try {
      final uris = [
        Uri.parse(
          'https://play.google.com/store/search?q=sms%20messenger&c=apps',
        ),
        Uri.parse('market://search?q=sms messenger'),
      ];

      bool launched = false;
      for (final uri in uris) {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
          launched = true;
          break;
        }
      }

      if (!launched) {
        AppLoaders.warningSnackBar(
          title: appLocalizations.cannotOpenStore,
          message: appLocalizations.installMessagingAppManually,
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: appLocalizations.storeError,
        message: '${appLocalizations.failedToOpenAppStore}: $e',
      );
    }
  }

  /// Beautiful Creator Row
  Widget _buildCreatorRow(BuildContext context, bool isDark) {
    return GestureDetector(
      onTap: () => _showAvatarFullScreen(context),
      child: Row(
        children: [
          /// Beautiful Circular Avatar with Shadow
          Hero(
            tag: 'creator_avatar_${place.userId}_${place.id}',
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.1),
                    blurRadius: 8,
                    spreadRadius: 1,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(25),
                child: CachedNetworkImage(
                  imageUrl: place.creatorAvatarUrl,
                  placeholder: (context, url) => Container(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                    child: Icon(
                      Icons.person,
                      size: 24,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade500,
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                    child: Icon(
                      Icons.person,
                      size: 24,
                      color: isDark
                          ? Colors.grey.shade400
                          : Colors.grey.shade500,
                    ),
                  ),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          /// Name & Rating
          Expanded(
            child: StreamBuilder<PlaceModel>(
              stream: PlaceRepository.instance.streamSinglePlace(place.id),
              initialData: place,
              builder: (context, snapshot) {
                final currentPlace = snapshot.data ?? place;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentPlace.creatorName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.white : AppColors.dark,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Iconsax.star,
                          size: 16,
                          color: Colors.amber.shade400,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          currentPlace.averageRating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700,
                          ),
                        ),
                        if (currentPlace.likeCount > 0) ...[
                          const SizedBox(width: 16),
                          Icon(
                            Iconsax.heart,
                            size: 14,
                            color: Colors.pink.shade400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            currentPlace.likeCount.toString(),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                );
              },
            ),
          ),

          /// Follow Button
          Obx(() {
            final creatorsController = Get.isRegistered<CreatorsController>()
                ? Get.find<CreatorsController>()
                : Get.put(CreatorsController());

            final isFollowing =
                creatorsController.followingStatus[place.userId] ?? false;
            final currentUserId = AuthenticationRepository.instance.getUserID;
            final isSelf = currentUserId == place.userId;

            if (isSelf) {
              return const SizedBox.shrink();
            }

            return GestureDetector(
              onTap: () => creatorsController.toggleFollow(place.userId),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isFollowing
                      ? (isDark ? Colors.grey.shade800 : Colors.grey.shade200)
                      : AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isFollowing
                        ? (isDark ? Colors.grey.shade700 : Colors.grey.shade300)
                        : AppColors.primaryColor,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isFollowing ? Iconsax.tick_circle5 : Iconsax.user_add,
                      size: 14,
                      color: isFollowing
                          ? (isDark
                                ? Colors.grey.shade300
                                : Colors.grey.shade700)
                          : Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      // isFollowing ? txt.following : txt.follow,
                      isFollowing ? txt.unfollow : txt.follow,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isFollowing
                            ? (isDark
                                  ? Colors.grey.shade300
                                  : Colors.grey.shade700)
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(width: 8),

          /// View Button
          Column(
            children: [
              GestureDetector(
                onTap: () => _showCreatorProfile(context, isDark),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                    border: Border.all(
                      color: isDark
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Iconsax.eye,
                    size: 16,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              GestureDetector(
                onTap: () async {
                  try {
                    final creatorController = Get.put(CreatorsController());

                    // Try to find creator in loaded list first
                    UserModel? creator;
                    try {
                      creator = creatorController.allCreators.firstWhere(
                        (c) => c.id == place.userId,
                      );
                    } catch (e) {
                      // Creator not in list, fetch from repository
                      final userRepo = Get.find<UserRepository>();
                      creator = await userRepo.fetchUserById(place.userId);
                    }

                    if (creator.id!.isNotEmpty) {
                      Get.to(() => CreatorDetailsScreen(creator: creator!));
                    } else {
                      AppLoaders.warningSnackBar(
                        title: AppLocalizations.of(context).creatorNotfound,
                        message: AppLocalizations.of(
                          context,
                        ).unableToLoadCreatorInfo,
                      );
                    }
                  } catch (e) {
                    debugPrint('Error loading creator: $e');
                    AppLoaders.errorSnackBar(
                      title: AppLocalizations.of(context).error,
                      message: AppLocalizations.of(
                        context,
                      ).failedToLoadCreatorDetails,
                    );
                  }
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                    border: Border.all(
                      color: isDark
                          ? Colors.grey.shade700
                          : Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    Iconsax.info_circle,
                    size: 16,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Show liked users popup
  void _showLikedUsersPopup(BuildContext context) {
    final usersController = Get.put(PlaceUsersController());
    usersController.showLikedUsersPopup(context, place.id);
  }

  /// Show viewed users popup
  void _showViewedUsersPopup(BuildContext context) {
    final usersController = Get.put(PlaceUsersController());
    usersController.showViewedUsersPopup(context, place.id);
  }

  /// Beautiful Stats Chips
  Widget _buildStatsChips(
    BuildContext context,
    bool isDark,
    PlaceController placeController,
  ) {
    return StreamBuilder<PlaceModel>(
      stream: PlaceRepository.instance.streamSinglePlace(place.id),
      initialData: place,
      builder: (context, snapshot) {
        final currentPlace = snapshot.data ?? place;
        final totalPhotos =
            (currentPlace.images?.length ?? 0) +
            (currentPlace.thumbnail.isNotEmpty ? 1 : 0);

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            /// Rating Chip
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.amber.withValues(alpha: isDark ? 0.3 : 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Iconsax.star, size: 14, color: Colors.amber.shade600),
                  const SizedBox(width: 6),
                  Text(
                    currentPlace.averageRating.toStringAsFixed(1),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: isDark
                          ? Colors.amber.shade300
                          : Colors.amber.shade800,
                    ),
                  ),
                ],
              ),
            ),

            /// Likes Chip
            GestureDetector(
              onTap: () => _showLikedUsersPopup(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.pink.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.pink.withValues(alpha: isDark ? 0.3 : 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.heart, size: 14, color: Colors.pink.shade400),
                    const SizedBox(width: 6),
                    Text(
                      currentPlace.likeCount.toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: isDark
                            ? Colors.pink.shade300
                            : Colors.pink.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// Views Chip
            GestureDetector(
              onTap: () => _showViewedUsersPopup(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: isDark ? 0.3 : 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Iconsax.eye, size: 14, color: Colors.green),
                    const SizedBox(width: 6),
                    Text(
                      placeController.formatCount(currentPlace.viewCount),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: isDark
                            ? Colors.green.shade300
                            : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            /// Photos Chip
            if (totalPhotos > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.blue.withValues(alpha: isDark ? 0.3 : 0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.image, size: 14, color: Colors.blue.shade500),
                    const SizedBox(width: 6),
                    Text(
                      totalPhotos.toString(),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                        color: isDark
                            ? Colors.blue.shade300
                            : Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  /// Show Avatar in Full Screen
  void _showAvatarFullScreen(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(20),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              // Full Screen Avatar
              Hero(
                tag: 'creator_avatar_${place.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: CachedNetworkImage(
                    imageUrl: place.creatorAvatarUrl,
                    placeholder: (context, url) => Container(
                      width: MediaQuery.of(context).size.width - 40,
                      height: MediaQuery.of(context).size.width - 40,
                      color: Colors.black.withValues(alpha: 0.3),
                      child: Center(
                        child: Icon(
                          Icons.person,
                          size: 80,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: MediaQuery.of(context).size.width - 40,
                      height: MediaQuery.of(context).size.width - 40,
                      color: Colors.black.withValues(alpha: 0.3),
                      child: Center(
                        child: Icon(
                          Icons.person,
                          size: 80,
                          color: Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    fit: BoxFit.cover,
                    width: MediaQuery.of(context).size.width - 40,
                    height: MediaQuery.of(context).size.width - 40,
                  ),
                ),
              ),

              // Close Button
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),

              // Creator Name Overlay
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        place.creatorName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // const SizedBox(height: 4),
                      // Text(
                      //   AppLocalizations.of(context).creator,
                      //   style: TextStyle(
                      //     color: Colors.white.withValues(alpha: 0.8),
                      //     fontSize: 14,
                      //   ),
                      // ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Show Creator Profile Bottom Sheet
  void _showCreatorProfile(BuildContext context, bool isDark) {
    final bgColor = isDark ? Colors.grey.shade900 : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black;
    final secondaryColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;

    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Draggable Handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey.shade700 : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Creator Info
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  // Large Avatar
                  GestureDetector(
                    onTap: () => _showAvatarFullScreen(context),
                    child: Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryColor.withValues(alpha: 0.3),
                          width: 3,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(35),
                        child: CachedNetworkImage(
                          imageUrl: place.creatorAvatarUrl,
                          placeholder: (context, url) => Container(
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                            child: Icon(
                              Icons.person,
                              size: 30,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade500,
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                            child: Icon(
                              Icons.person,
                              size: 30,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey.shade500,
                            ),
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Creator Details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          place.creatorName,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Iconsax.star,
                              size: 16,
                              color: Colors.amber.shade400,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              place.averageRating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.amber.shade400,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 4,
                              height: 4,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: secondaryColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              Iconsax.heart,
                              size: 14,
                              color: Colors.pink.shade400,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              place.likeCount.toString(),
                              style: TextStyle(
                                fontSize: 14,
                                color: secondaryColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Stats Grid
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.count(
                crossAxisCount: 3,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  _buildStatItem(
                    isDark,
                    icon: Iconsax.location,
                    value: CreatorsController.instance
                        .getCreatorStats(place.userId)
                        .places
                        .toString(),

                    // value: place.reviewsCount.toString(),
                    // label: 'Places',
                    label: txt.places,
                    color: Colors.green,
                  ),
                  _buildStatItem(
                    isDark,
                    icon: Iconsax.star,
                    // value: '24',
                    value: place.reviewsCount.toString(),
                    // label: 'Reviews',
                    label: txt.reviews,
                    color: Colors.amber,
                  ),
                  _buildStatItem(
                    isDark,
                    icon: Iconsax.eye,
                    value: PlaceController.instance.formatCount(
                      place.viewCount,
                    ),
                    // label: 'Views',
                    label: txt.views,
                    color: Colors.blue,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // // Action Buttons
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 20),
            //   child: Row(
            //     children: [
            //       Expanded(
            //         child: OutlinedButton(
            //           onPressed: () {},
            //           style: OutlinedButton.styleFrom(
            //             padding: const EdgeInsets.symmetric(vertical: 12),
            //             shape: RoundedRectangleBorder(
            //               borderRadius: BorderRadius.circular(12),
            //             ),
            //             side: BorderSide(
            //               color: isDark
            //                   ? Colors.grey.shade700
            //                   : Colors.grey.shade300,
            //             ),
            //           ),
            //           child: Icon(Iconsax.message, color: textColor),
            //         ),
            //       ),
            //       const SizedBox(width: 12),
            //       Expanded(
            //         child: ElevatedButton(
            //           onPressed: () {},
            //           style: ElevatedButton.styleFrom(
            //             padding: const EdgeInsets.symmetric(vertical: 12),
            //             shape: RoundedRectangleBorder(
            //               borderRadius: BorderRadius.circular(12),
            //             ),
            //             backgroundColor: AppColors.primaryColor,
            //           ),
            //           child: Icon(Iconsax.add, color: Colors.white),
            //         ),
            //       ),
            //     ],
            //   ),
            // ),

            // const SizedBox(height: 20),
          ],
        ),
      ),
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
    );
  }

  Widget _buildStatItem(
    bool isDark, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade800 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.grey.shade700 : Colors.grey.shade200,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withValues(alpha: isDark ? 0.2 : 0.1),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date, AppLocalizations appLocalizations) {
    if (date == null) return '';
    return appLocalizations.formatRelativeDate(date);
  }

  Future<void> _launchWebsite(
    String url,
    AppLocalizations appLocalizations,
  ) async {
    try {
      String formattedUrl = url;
      if (!formattedUrl.startsWith('http://') &&
          !formattedUrl.startsWith('https://')) {
        formattedUrl = 'https://$formattedUrl';
      }

      final uri = Uri.parse(formattedUrl);

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        AppLoaders.warningSnackBar(
          title: appLocalizations.cannotOpenLink,
          message: '${appLocalizations.couldNotLaunchWebsite}: $url',
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: appLocalizations.error,
        message: '${appLocalizations.cannotOpenLink}: ${e.toString()}',
      );
    }
  }

  String _formatWebsiteUrl(String url) {
    String displayUrl = url
        .replaceAll('https://', '')
        .replaceAll('http://', '')
        .replaceAll('www.', '');

    if (displayUrl.endsWith('/')) {
      displayUrl = displayUrl.substring(0, displayUrl.length - 1);
    }

    return displayUrl;
  }
}
