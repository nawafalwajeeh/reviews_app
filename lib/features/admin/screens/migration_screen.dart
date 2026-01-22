import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:reviews_app/utils/migrations/user_fields_migration.dart';
import 'package:reviews_app/utils/popups/loaders.dart';

/// Admin screen to run database migrations
class MigrationScreen extends StatefulWidget {
  const MigrationScreen({super.key});

  @override
  State<MigrationScreen> createState() => _MigrationScreenState();
}

class _MigrationScreenState extends State<MigrationScreen> {
  bool isChecking = false;
  bool isMigrating = false;
  Map<String, int>? migrationStatus;

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  Future<void> _checkStatus() async {
    setState(() => isChecking = true);
    try {
      final status = await UserFieldsMigration.checkMigrationStatus();
      setState(() => migrationStatus = status);
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      setState(() => isChecking = false);
    }
  }

  Future<void> _runMigration() async {
    // Confirmation dialog
    final confirmed = await Get.defaultDialog<bool>(
      title: txt.confirmMigration,
      middleText: txt.migrationConfirmMessage,
      textConfirm: txt.yesMigrate,
      textCancel: txt.cancel,
      confirmTextColor: Colors.white,
      onConfirm: () => Get.back(result: true),
      onCancel: () => Get.back(result: false),
    );

    if (confirmed != true) return;

    setState(() => isMigrating = true);
    try {
      await UserFieldsMigration.migrateAllUsers();
      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.migrationCompletedSuccessfully,
      );
      await _checkStatus(); // Refresh status
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: txt.migrationFailed,
        message: e.toString(),
      );
    } finally {
      setState(() => isMigrating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(txt.databaseMigration),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(AppSizes.md),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.info_circle, color: Colors.blue, size: 30),
                  const SizedBox(width: AppSizes.md),
                  Expanded(
                    child: Text(
                      txt.migrationDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),

            // Status Card
            if (isChecking)
              const Center(child: CircularProgressIndicator())
            else if (migrationStatus != null) ...[
              Text(
                txt.migrationStatus,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              _buildStatusCard(
                txt.totalUsers,
                migrationStatus!['total'].toString(),
                Iconsax.people,
                Colors.blue,
                dark,
              ),
              const SizedBox(height: AppSizes.sm),
              _buildStatusCard(
                txt.fullyMigrated,
                migrationStatus!['fullyMigrated'].toString(),
                Iconsax.tick_circle,
                Colors.green,
                dark,
              ),
              const SizedBox(height: AppSizes.sm),
              _buildStatusCard(
                txt.needIsAdmin,
                migrationStatus!['needsIsAdmin'].toString(),
                Iconsax.warning_2,
                Colors.orange,
                dark,
              ),
              const SizedBox(height: AppSizes.sm),
              _buildStatusCard(
                txt.needIsBanned,
                migrationStatus!['needsIsBanned'].toString(),
                Iconsax.warning_2,
                Colors.orange,
                dark,
              ),
              const SizedBox(height: AppSizes.sm),
              _buildStatusCard(
                txt.needRole,
                migrationStatus!['needsRole'].toString(),
                Iconsax.warning_2,
                Colors.orange,
                dark,
              ),
            ],

            const SizedBox(height: AppSizes.spaceBtwSections),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isChecking || isMigrating ? null : _checkStatus,
                icon: const Icon(Iconsax.refresh),
                label: Text(txt.refreshStatus),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    isMigrating ||
                        migrationStatus?['fullyMigrated'] ==
                            migrationStatus?['total']
                    ? null
                    : _runMigration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                icon: isMigrating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Iconsax.arrow_right_3),
                label: Text(isMigrating ? txt.migrating : txt.runMigration),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool dark,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkContainer : AppColors.lightContainer,
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: AppSizes.md),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
