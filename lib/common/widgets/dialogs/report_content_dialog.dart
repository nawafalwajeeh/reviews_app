import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/review/controllers/report_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../../localization/app_localizations.dart';

class ReportContentDialog extends StatefulWidget {
  final String contentId;
  final String contentType; // 'place', 'review', 'post'

  const ReportContentDialog({
    super.key,
    required this.contentId,
    required this.contentType,
  });

  @override
  State<ReportContentDialog> createState() => _ReportContentDialogState();
}

class _ReportContentDialogState extends State<ReportContentDialog> {
  String? _selectedReason;
  final TextEditingController _descriptionController = TextEditingController();
  final ReportController controller = Get.put(ReportController());
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppHelperFunctions.isDarkMode(context);
    final localizations = AppLocalizations.of(context);

    // Localized reasons
    final List<String> reasons = [
      localizations.inappropriateContent,
      localizations.spamOrScam,
      localizations.harassmentOrBullying,
      localizations.misinformation,
      localizations.offensiveLanguage,
      localizations.other,
    ];

    return SingleChildScrollView(
      child: Container(
        decoration: BoxDecoration(
          // color: isDark ? AppColors.darkContainer : AppColors.white,
          color: isDark ? AppColors.dark : AppColors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppSizes.cardRadiusLg),
            topRight: Radius.circular(AppSizes.cardRadiusLg),
          ),
        ),
        padding: EdgeInsets.only(
          bottom:
              MediaQuery.of(context).viewInsets.bottom + AppSizes.defaultSpace,
          left: AppSizes.defaultSpace,
          right: AppSizes.defaultSpace,
          top: AppSizes.defaultSpace,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizations.reportContent,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                IconButton(
                  onPressed: () => Get.back(),
                  icon: Icon(
                    Icons.close,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            Text(
              localizations.whyReport,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),

            // Reasons List
            ...reasons.map(
              (reason) => RadioListTile<String>(
                title: Text(
                  reason,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                value: reason,
                groupValue: _selectedReason,
                onChanged: (value) {
                  setState(() {
                    _selectedReason = value;
                  });
                },
                activeColor: AppColors.primaryColor,
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            ),

            // Optional Description
            if (_selectedReason == localizations.other) ...[
              const SizedBox(height: AppSizes.spaceBtwItems),
              TextField(
                controller: _descriptionController,
                maxLines: 2,
                style: Theme.of(context).textTheme.bodyMedium,
                decoration: InputDecoration(
                  hintText: localizations.describeIssue,
                  hintStyle: Theme.of(context).textTheme.bodySmall,
                  filled: true,
                  fillColor: isDark
                      ? Colors.black.withValues(alpha: 0.2)
                      : Colors.grey.withValues(alpha: 0.1),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppSizes.inputFieldRadius,
                    ),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ],

            const SizedBox(height: AppSizes.spaceBtwSections),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (_selectedReason == null || _isLoading)
                    ? null
                    : _submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  disabledBackgroundColor: Colors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(localizations.submit),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitReport() async {
    if (_selectedReason == null) return;

    setState(() => _isLoading = true);

    try {
      await controller.submitReport(
        contentId: widget.contentId,
        contentType: widget.contentType,
        reason: _selectedReason!,
        description: _descriptionController.text.trim(),
      );

      Get.back(); // Close dialog

      // Show Success Message
      Get.snackbar(
        AppLocalizations.of(context).reportSubmitted,
        AppLocalizations.of(context).reportSubmittedMessage,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar(
        AppLocalizations.of(context).error,
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
