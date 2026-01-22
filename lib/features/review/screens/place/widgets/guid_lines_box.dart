import 'package:flutter/material.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';

import '../../../../../utils/constants/sizes.dart';
import '../../../../../utils/helpers/helper_functions.dart';

class CommunityGuidelinesBox extends StatelessWidget {
  const CommunityGuidelinesBox({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    return GestureDetector(
      onTap: () => _showGuidelinesDialog(context),
      child: Container(
        decoration: BoxDecoration(
          color: dark ? AppColors.dark : AppColors.grey,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(
              blurRadius: 4,
              color: AppColors.dark,
              offset: Offset(0, 1),
            ),
          ],
        ),
        padding: const EdgeInsets.all(AppSizes.defaultSpace / 2),
        child: Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: dark ? AppColors.white : AppColors.primaryColor,
            ),
            const SizedBox(width: AppSizes.spaceBtwItems - 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).communityGuidelines,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: dark ? AppColors.white : AppColors.primaryColor,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).ensureAppropriate,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: dark ? AppColors.white : AppColors.primaryColor,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: dark ? AppColors.white : AppColors.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  void _showGuidelinesDialog(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  size: 40,
                  color: AppColors.primaryColor,
                ),
              ),
              const SizedBox(height: 16),

              Text(
                AppLocalizations.of(context).communityGuidelines,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Guidelines List
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildGuidelineItem(
                        context,
                        Icons.check_circle_outline,
                        AppLocalizations.of(context).beRespectful,
                        AppLocalizations.of(context).beRespectfulDesc,
                        dark,
                      ),
                      _buildGuidelineItem(
                        context,
                        Icons.image_outlined,
                        AppLocalizations.of(context).appropriateContent,
                        AppLocalizations.of(context).appropriateContentDesc,
                        dark,
                      ),
                      _buildGuidelineItem(
                        context,
                        Icons.verified_outlined,
                        AppLocalizations.of(context).accurateInformation,
                        AppLocalizations.of(context).accurateInformationDesc,
                        dark,
                      ),
                      _buildGuidelineItem(
                        context,
                        Icons.copyright_outlined,
                        AppLocalizations.of(context).respectCopyright,
                        AppLocalizations.of(context).respectCopyrightDesc,
                        dark,
                      ),
                      _buildGuidelineItem(
                        context,
                        Icons.block_outlined,
                        AppLocalizations.of(context).noSpam,
                        AppLocalizations.of(context).noSpamDesc,
                        dark,
                      ),
                      _buildGuidelineItem(
                        context,
                        Icons.report_outlined,
                        AppLocalizations.of(context).reportIssues,
                        AppLocalizations.of(context).reportIssuesDesc,
                        dark,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Close Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(AppLocalizations.of(context).iUnderstand),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuidelineItem(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    bool dark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: dark ? Colors.grey.shade400 : Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
