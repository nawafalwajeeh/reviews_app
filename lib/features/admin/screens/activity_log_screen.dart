import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/images/circular_image.dart';
import 'package:reviews_app/common/widgets/loaders/animation_loader.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/image_strings.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/formatters/formatter.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:reviews_app/localization/app_localizations.dart';

import 'admin_search_screen.dart';
import 'category_management_screen.dart';
import 'content_management_screen.dart';
import 'user_management_screen.dart';

class ActivityLogController extends GetxController {
  static ActivityLogController get instance => Get.find();

  final _db = FirebaseFirestore.instance;
  final isLoading = false.obs;
  final logs = <ActivityLogModel>[].obs;
  final filteredLogs = <ActivityLogModel>[].obs;

  // Filters
  final selectedType = 'All'.obs;
  final searchQuery = ''.obs;

  // --- Management ---
  Future<void> deleteLog(String logId) async {
    final loc = AppLocalizations.of(Get.context!);
    try {
      Get.defaultDialog(
        title: loc.deleteLog,
        middleText: loc.deleteLogConfirm,
        textConfirm: loc.delete,
        textCancel: loc.cancel,
        confirmTextColor: Colors.white,
        buttonColor: Colors.red,
        onConfirm: () async {
          Get.back(); // Close dialog
          isLoading.value = true;
          await _db.collection('ActivityLogs').doc(logId).delete();
          logs.removeWhere((l) => l.id == logId);
          applyFilters();
          AppHelperFunctions.showSnackBar(loc.logDeleted);
        },
      );
    } catch (e) {
      AppHelperFunctions.showSnackBar(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> clearAllLogs() async {
    final loc = AppLocalizations.of(Get.context!);
    try {
      Get.defaultDialog(
        title: loc.clearAllLogs,
        middleText: loc.clearAllLogsConfirm,
        textConfirm: loc.clearAll,
        textCancel: loc.cancel,
        confirmTextColor: Colors.white,
        buttonColor: Colors.red,
        onConfirm: () async {
          Get.back(); // Close dialog
          isLoading.value = true;

          // Note: Firestore batch delete has a limit of 500
          final snapshot = await _db.collection('ActivityLogs').get();
          final batch = _db.batch();
          for (var doc in snapshot.docs) {
            batch.delete(doc.reference);
          }
          await batch.commit();

          logs.clear();
          applyFilters();
          AppHelperFunctions.showSnackBar(loc.logsCleared);
        },
      );
    } catch (e) {
      AppHelperFunctions.showSnackBar(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchLogs();
  }

  Future<void> fetchLogs() async {
    // final loc = AppLocalizations.of(Get.context!);
    try {
      isLoading.value = true;
      final snapshot = await _db
          .collection('ActivityLogs')
          .orderBy('Timestamp', descending: true)
          .limit(100)
          .get();

      final allLogs = snapshot.docs
          .map((doc) => ActivityLogModel.fromSnapshot(doc))
          .toList();

      logs.assignAll(allLogs);
      applyFilters();
    } catch (e) {
      AppHelperFunctions.showSnackBar(e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  void applyFilters() {
    var result = logs.toList();

    // Type Filter
    if (selectedType.value != 'All') {
      result = result
          .where((l) => l.type == selectedType.value.toLowerCase())
          .toList();
    }

    // Search Filter
    if (searchQuery.value.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      result = result
          .where(
            (l) =>
                l.userName.toLowerCase().contains(query) ||
                l.description.toLowerCase().contains(query) ||
                (l.targetId?.toLowerCase().contains(query) ?? false),
          )
          .toList();
    }

    filteredLogs.assignAll(result);
  }

  void setTypeFilter(String? type) {
    if (type != null) {
      selectedType.value = type;
      applyFilters();
    }
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
    applyFilters();
  }
}

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ActivityLogController());
    final dark = AppHelperFunctions.isDarkMode(context);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(loc.activityMonitor),
        actions: [
          IconButton(
            onPressed: () => controller.clearAllLogs(),
            icon: const Icon(Iconsax.trash, color: Colors.red),
            tooltip: loc.clearAllLogs,
          ),
          IconButton(
            onPressed: () => controller.fetchLogs(),
            icon: const Icon(Iconsax.refresh),
            tooltip: loc.refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          // Header with Filters
          _buildFilterHeader(context, controller, dark, loc),

          // Log List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.filteredLogs.isEmpty) {
                return Center(
                  child: AppAnimationLoaderWidget(
                    text: loc.noActivitiesFound,
                    animation: AppImages.docerAnimation,
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppSizes.defaultSpace),
                itemCount: controller.filteredLogs.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSizes.spaceBtwItems),
                itemBuilder: (_, index) => ActivityLogCard(
                  log: controller.filteredLogs[index],
                  loc: loc,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterHeader(
    BuildContext context,
    ActivityLogController controller,
    bool dark,
    AppLocalizations loc,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.defaultSpace),
      decoration: BoxDecoration(
        color: dark ? AppColors.darkContainer : AppColors.lightContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppSizes.cardRadiusLg),
          bottomRight: Radius.circular(AppSizes.cardRadiusLg),
        ),
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            onChanged: controller.setSearchQuery,
            decoration: InputDecoration(
              prefixIcon: const Icon(Iconsax.search_normal),
              hintText: loc.searchActivityHint,
              fillColor: dark ? AppColors.dark : AppColors.white,
              filled: true,
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          // Dropdown Filter
          Row(
            children: [
              const Icon(Iconsax.filter, size: 20),
              const SizedBox(width: AppSizes.sm),
              Text(
                loc.filterByType,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(width: AppSizes.md),
              Expanded(
                child: Obx(
                  () => DropdownButtonFormField<String>(
                    initialValue: controller.selectedType.value,
                    decoration: const InputDecoration(
                      contentPadding: EdgeInsets.symmetric(horizontal: 12),
                    ),
                    items:
                        [
                          'All',
                          'system',
                          'user',
                          'content',
                          'admin',
                          'engagement',
                          'category',
                        ].map((t) {
                          return DropdownMenuItem(
                            value: t,
                            child: Text(_getLocalizedTypeName(t, loc)),
                          );
                        }).toList(),
                    onChanged: (value) => controller.setTypeFilter(value),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _getLocalizedTypeName(String type, AppLocalizations loc) {
    switch (type.toLowerCase()) {
      case 'all':
        return txt.all;
      case 'system':
        return loc.system;
      case 'user':
        return loc.user;
      case 'content':
        return txt.content;
      case 'admin':
        return loc.admin;
      case 'engagement':
        return loc.engagement;
      case 'category':
        return txt.category;
      default:
        return type.capitalizeFirst ?? type;
    }
  }
}

class ActivityLogCard extends StatelessWidget {
  final ActivityLogModel log;
  final AppLocalizations loc;

  const ActivityLogCard({super.key, required this.log, required this.loc});

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    final typeColor = _getTypeColor(log.type);

    return InkWell(
      onTap: () => _navigateToTarget(log),
      borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppSizes.md),
        decoration: BoxDecoration(
          color: dark ? AppColors.darkContainer : AppColors.white,
          borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
          border: Border.all(color: typeColor.withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Info & Time
            Row(
              children: [
                AppCircularImage(
                  image: log.userAvatar,
                  width: 32,
                  height: 32,
                  isNetworkImage: true,
                  padding: 0,
                ),
                const SizedBox(width: AppSizes.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.userName,
                        style: Theme.of(
                          context,
                        ).textTheme.titleSmall?.copyWith(fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${_getLocalizedRole(log.userRole, loc)} • ${AppFormatter.formatDate(log.timestamp)}',
                        style: Theme.of(
                          context,
                        ).textTheme.labelSmall?.copyWith(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getLocalizedTypeName(log.type, loc).toUpperCase(),
                    style: TextStyle(
                      color: typeColor,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () =>
                      ActivityLogController.instance.deleteLog(log.id!),
                  icon: const Icon(Iconsax.trash, size: 14, color: Colors.red),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.sm),

            // Description
            Text(
              log.description,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
            ),

            // Enhanced Target Info (Rich & Compact)
            if (log.targetId != null) ...[
              const SizedBox(height: AppSizes.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.grey.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.link, size: 12, color: AppColors.primaryColor),
                    const SizedBox(width: 6),
                    // Target Avatar (If metadata exists)
                    if (log.metadata?['targetAvatar'] != null) ...[
                      AppCircularImage(
                        image: log.metadata!['targetAvatar'],
                        width: 18,
                        height: 18,
                        isNetworkImage: true,
                        padding: 0,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        '${_getLocalizedTargetType(log.targetType ?? "Object", loc)}: ${log.metadata?['targetName'] ?? log.targetId}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Email Metadata (Explicitly for Auth Logs)
            if (log.metadata?['email'] != null) ...[
              const SizedBox(height: AppSizes.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Iconsax.sms, size: 12, color: Colors.blue),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        log.metadata!['email'],
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.blue,
                          fontWeight: FontWeight.w500,
                          fontSize: 10,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _navigateToTarget(ActivityLogModel log) {
    if (log.targetId == null || log.targetType == null) return;
    AppHelperFunctions.triggerHapticFeedback();

    final targetType = log.targetType!.toLowerCase();

    switch (targetType) {
      case 'user':
        Get.to(() => UserManagementScreen(initialSearch: log.targetId));
        break;
      case 'post':
        Get.to(
          () => ContentManagementScreen(
            initialSearch: log.targetId,
            initialTab: 0,
          ),
        );
        break;
      case 'place':
        Get.to(
          () => ContentManagementScreen(
            initialSearch: log.targetId,
            initialTab: 1,
          ),
        );
        break;
      case 'category':
        Get.to(() => CategoryManagementScreen(initialSearch: log.targetId));
        break;
      default:
        // Attempt generic search in search screen
        Get.to(() => const AdminSearchScreen());
        break;
    }
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'system':
        return Colors.blue;
      case 'user':
        return Colors.orange;
      case 'content':
        return Colors.green;
      case 'admin':
        return Colors.purple;
      case 'engagement':
        return Colors.pink;
      case 'category':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  String _getLocalizedRole(String role, AppLocalizations loc) {
    switch (role.toLowerCase()) {
      case 'superadmin':
        return loc.roleSuperAdmin;
      case 'admin':
        return loc.roleAdmin;
      case 'user':
        return loc.roleUser;
      case 'creator':
        return loc.roleCreator;
      case 'system':
        return loc.roleSystem;
      default:
        // Handle camelCase variants
        if (role.toLowerCase() == 'superadmin') return loc.roleSuperAdmin;
        return role.capitalizeFirst ?? role;
    }
  }

  String _getLocalizedTargetType(String type, AppLocalizations loc) {
    switch (type.toLowerCase()) {
      case 'user':
        return loc.targetUser;
      case 'place':
        return loc.targetPlace;
      case 'post':
        return loc.targetPost;
      case 'comment':
        return loc.targetComment;
      case 'category':
        return loc.targetCategory;
      default:
        return type.capitalizeFirst ?? type;
    }
  }

  String _getLocalizedTypeName(String type, AppLocalizations loc) {
    switch (type.toLowerCase()) {
      case 'system':
        return loc.logTypeSystem;
      case 'user':
        return loc.logTypeUser;
      case 'content':
        return loc.logTypeContent;
      case 'admin':
        return loc.logTypeAdmin;
      case 'engagement':
        return loc.logTypeEngagement;
      case 'category':
        return loc.logTypeCategory;
      default:
        return type.capitalizeFirst ?? type;
    }
  }
}
