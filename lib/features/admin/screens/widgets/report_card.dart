import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/common/widgets/images/rounded_image.dart';

class ReportCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final String type; // 'Place' or 'Post'
  final int reportCount;
  final bool isHidden;
  final VoidCallback onUnhide;
  final VoidCallback onHide;
  final VoidCallback onDelete;
  final VoidCallback onWarning;
  final VoidCallback onViewDetails;
  final VoidCallback onReject;

  const ReportCard({
    super.key,
    required this.data,
    required this.type,
    required this.reportCount,
    required this.isHidden,
    required this.onUnhide,
    required this.onHide,
    required this.onDelete,
    required this.onWarning,
    required this.onViewDetails,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final loc = AppLocalizations.of(context);

    // Extract Data based on Type
    String title = '';
    String description = '';
    String imageUrl = '';
    String ownerName = '';

    // Safety check for nulls
    data.forEach((key, value) {
      if (value == null) {
        // Log or handle null? Handled below with ?? defaults
      }
    });

    if (type == 'Place') {
      title = data['Title'] ?? loc.unnamedPlace;
      description = data['Description'] ?? '';
      imageUrl = data['Thumbnail'] ?? '';
      if (imageUrl.isEmpty &&
          data['Images'] != null &&
          (data['Images'] as List).isNotEmpty) {
        imageUrl = data['Images'][0];
      }
      ownerName = data['CreatorName'] ?? loc.unknown;
    } else {
      title = data['title'] ?? loc.untitledPost;
      description = data['content'] ?? '';
      if (data['images'] != null && (data['images'] as List).isNotEmpty) {
        imageUrl = (data['images'] as List)[0];
      }
      ownerName = data['userName'] ?? loc.unknown;
    }

    return Card(
      color: dark ? AppColors.darkContainer : AppColors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
        side: isHidden
            ? BorderSide(color: Colors.red.withValues(alpha: 0.5), width: 2)
            : BorderSide.none,
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Type tag, Report Count, Actions
            Row(
              children: [
                _buildTag(
                  context,
                  type == 'Place' ? loc.places : loc.posts,
                  type == 'Place' ? Colors.purple : Colors.blue,
                ),
                const SizedBox(width: AppSizes.xs),
                if (isHidden) _buildTag(context, loc.visibilityHidden, Colors.red),

                const Spacer(),

                Icon(Iconsax.flag, color: Colors.orange, size: 16),
                const SizedBox(width: 4),
                Text(
                  loc.reportsCount(reportCount),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),

            // Content Area
            GestureDetector(
              onTap: onViewDetails, // Allow tapping content to view details
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  AppRoundedImage(
                    imageUrl: imageUrl,
                    isNetworkImage: imageUrl.isNotEmpty,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    backgroundColor: dark ? Colors.black : Colors.grey[200],
                    applyImageRadius: true,
                    borderRadius: AppSizes.sm,
                  ),
                  const SizedBox(width: AppSizes.sm),

                  // Text Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          loc.byAuthor(ownerName),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(),

            // Actions Bar
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildActionButton(
                  context,
                  label: loc.reject,
                  icon: Iconsax.tick_square,
                  color: Colors.green,
                  onTap: onReject,
                ),

                if (isHidden)
                  _buildActionButton(
                    context,
                    label: loc.unhide,
                    icon: Iconsax.eye,
                    color: Colors.green,
                    onTap: onUnhide,
                  ),

                if (!isHidden)
                  _buildActionButton(
                    context,
                    label: loc.hide,
                    icon: Iconsax.eye_slash,
                    color: Colors.red,
                    onTap: onHide,
                  ),

                _buildActionButton(
                  context,
                  label: loc.reportWarning,
                  icon: Iconsax.warning_2,
                  color: Colors.orange,
                  onTap: onWarning,
                ),

                _buildActionButton(
                  context,
                  label: loc.delete,
                  icon: Iconsax.trash,
                  color: Colors.red,
                  onTap: onDelete,
                ),

                _buildActionButton(
                  context,
                  label: loc.view,
                  icon: Iconsax.arrow_right_3,
                  color: Colors.blue,
                  onTap: onViewDetails,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(BuildContext context, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.xs),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall!.apply(color: color, fontWeightDelta: 2),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.apply(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
