import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/review/models/category_model.dart';
import 'package:reviews_app/utils/formatters/formatter.dart';
import 'package:reviews_app/utils/logging/logger.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/data/services/audit/audit_service.dart';
import 'package:reviews_app/features/admin/models/activity_log_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';

import 'package:reviews_app/features/review/models/category_extension.dart';
import 'package:flutter/material.dart';

class AdminCategoryController extends GetxController {
  static AdminCategoryController get instance => Get.find();

  final _db = FirebaseFirestore.instance;
  final isLoading = false.obs;
  AppLocalizations get txt => AppLocalizations.of(Get.context!);

  final categories = <CategoryModel>[].obs; // Displayed list (filtered)
  final _allCategories = <CategoryModel>[]; // Private full cache
  final searchQuery = ''.obs;
  final isRearrangeMode = false.obs;

  // Cache for localized category names
  final Map<String, String> _localizedCategoryCache = {};

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  /// Fetch all categories once from Firestore
  Future<void> fetchCategories() async {
    try {
      isLoading.value = true;

      // Raw fetch to ensure we get everything
      final snapshot = await _db.collection('Categories').get();

      _allCategories.clear();
      _allCategories.addAll(
        snapshot.docs.map((e) => CategoryModel.fromSnapshot(e)),
      );

      // Initial sort by order
      _allCategories.sort((a, b) => a.order.compareTo(b.order));

      // Update the reactive list
      filterCategories(searchQuery.value);
    } catch (e) {
      AppLoggerHelper.error('Error fetching categories: $e');
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Get Cached Localized CategoryName (Replicated from CategoryController)
  String getCachedLocalizedCategoryName(
    String categoryId,
    BuildContext context,
  ) {
    final cacheKey =
        '${categoryId}_${Localizations.localeOf(context).languageCode}';

    if (_localizedCategoryCache.containsKey(cacheKey)) {
      return _localizedCategoryCache[cacheKey]!;
    }

    // If not cached, get it and cache it. Use _allCategories as source.
    final category = _allCategories.firstWhere(
      (cat) => cat.id == categoryId,
      orElse: () => CategoryModel.empty(),
    );

    final localizedName = category.id.isNotEmpty
        ? category.getLocalizedName(context)
        : AppLocalizations.of(context).categoryNotFound;

    _localizedCategoryCache[cacheKey] = localizedName;
    return localizedName;
  }

  /// Perform local search without network overhead (Pro Search)
  /// Updated to support localized search using context
  void filterCategories(String query, {BuildContext? context}) {
    searchQuery.value = query;

    if (query.trim().isEmpty) {
      categories.assignAll(_allCategories);
      return;
    }

    // If context is available, use the superior localized search logic
    if (context != null) {
      categories.assignAll(
        _allCategories.where((category) {
          final localizedName = getCachedLocalizedCategoryName(
            category.id,
            context,
          ).toLowerCase();
          return localizedName.contains(query.toLowerCase());
        }).toList(),
      );
      return;
    }

    // Fallback Legacy Search (if no context)
    final normalizedQuery = AppFormatter.normalizeSearchText(query);
    final queryTerms = normalizedQuery
        .split(' ')
        .where((t) => t.isNotEmpty)
        .toList();

    final filtered = _allCategories.where((c) {
      final normalizedId = c.id.toLowerCase();
      final targets = [
        normalizedId,
        // Normalized targets
        AppFormatter.normalizeSearchText(c.name),
        AppFormatter.normalizeSearchText(c.nameEn),
        AppFormatter.normalizeSearchText(c.nameAr),
        AppFormatter.normalizeSearchText(c.singularNameEn),
        AppFormatter.normalizeSearchText(c.singularNameAr),
        // Raw targets
        c.name.toLowerCase(),
        c.nameEn.toLowerCase(),
        c.nameAr.toLowerCase(),
        c.singularNameEn.toLowerCase(),
        c.singularNameAr.toLowerCase(),
      ].where((t) => t.isNotEmpty).toList();

      return queryTerms.every(
        (term) => targets.any((target) => target.contains(term)),
      );
    }).toList();

    categories.assignAll(filtered);
  }

  Future<void> createCategory(
    String nameEn,
    String nameAr,
    String singularNameEn,
    String singularNameAr,
    String icon,
  ) async {
    try {
      isLoading.value = true;

      // 1. Calculate Next Sequential ID
      int maxId = 0;
      for (var category in categories) {
        final id = int.tryParse(category.id);
        if (id != null && id > maxId) {
          maxId = id;
        }
      }
      final newId = (maxId + 1).toString();

      // 2. Calculate Order (Append to end)
      final maxOrder = categories.isEmpty
          ? 0
          : categories.map((c) => c.order).reduce((a, b) => a > b ? a : b);

      final newCategory = CategoryModel(
        id: newId,
        name: nameEn, // Default name is English
        nameEn: nameEn,
        nameAr: nameAr,
        singularNameEn: singularNameEn,
        singularNameAr: singularNameAr,
        image: '',
        isFeatured: false,
        iconKey: icon,
        order: maxOrder + 1,
        isVisible: true,
      );

      // 3. Save with specific ID using .set()
      await _db.collection('Categories').doc(newId).set({
        ...newCategory.toJson(),
        'IsSystemCategory': false,
        'CreatedAt': FieldValue.serverTimestamp(),
      });

      // 4. Update UI
      await fetchCategories();
      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.categoryCreated,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.category,
        description: txt.categoryCreatedWithName(nameEn),
        targetId: newId,
        targetType: 'Category',
        metadata: {'targetName': nameEn, 'nameAr': nameAr, 'icon': icon},
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateCategory({
    required String id,
    required String nameEn,
    required String nameAr,
    required String singularNameEn,
    required String singularNameAr,
    required String icon,
  }) async {
    try {
      isLoading.value = true;

      final existingCategory = categories.firstWhere((c) => c.id == id);
      final updatedCategory = existingCategory.copyWith(
        name: nameEn,
        nameEn: nameEn,
        nameAr: nameAr,
        singularNameEn: singularNameEn,
        singularNameAr: singularNameAr,
        iconKey: icon,
      );

      await _db
          .collection('Categories')
          .doc(id)
          .update(updatedCategory.toJson());

      // Update local cache
      final cacheIndex = _allCategories.indexWhere((c) => c.id == id);
      if (cacheIndex != -1) {
        _allCategories[cacheIndex] = updatedCategory;
      }

      // Update current displayed list
      final displayIndex = categories.indexWhere((c) => c.id == id);
      if (displayIndex != -1) {
        categories[displayIndex] = updatedCategory;
      }

      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.categoryUpdated,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.category,
        description: txt.categoryUpdatedWithName(nameEn),
        targetId: id,
        targetType: 'Category',
        metadata: {'targetName': nameEn, 'nameAr': nameAr, 'icon': icon},
      );
    } catch (e) {
      AppLoggerHelper.error('Error updating category: $e');
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleVisibility(String categoryId, bool currentStatus) async {
    try {
      // We don't have isVisible in CategoryModel explicitly sometimes, checking how it was used in screen
      // It was used as extra field. Let's assume we might need to add it to model or just update doc.
      // Based on previous code: .update({'IsVisible': !currentValue});

      await _db.collection('Categories').doc(categoryId).update({
        'IsVisible': !currentStatus,
      });

      // Refresh to reflect changes
      // await fetchCategories();

      // Update both lists to avoid flicker and maintain consistency
      final cacheIndex = _allCategories.indexWhere((c) => c.id == categoryId);
      if (cacheIndex != -1) {
        _allCategories[cacheIndex] = _allCategories[cacheIndex].copyWith(
          isVisible: !currentStatus,
        );
      }

      final displayIndex = categories.indexWhere((c) => c.id == categoryId);
      if (displayIndex != -1) {
        categories[displayIndex] = categories[displayIndex].copyWith(
          isVisible: !currentStatus,
        );
      }
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _db.collection('Categories').doc(categoryId).delete();
      categories.removeWhere((c) => c.id == categoryId);
      AppLoaders.successSnackBar(
        title: txt.success,
        message: txt.categoryDeleted,
      );

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.category,
        description: txt.categoryDeleted,
        targetId: categoryId,
        targetType: 'Category',
        metadata: {'targetName': categoryId, 'isDelete': true},
      );
    } catch (e) {
      AppLoaders.errorSnackBar(title: txt.error, message: e.toString());
    }
  }

  Future<void> updateSortOrder(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final item = categories.removeAt(oldIndex);
    categories.insert(newIndex, item);

    // Update local order values immediately for UI consistency
    for (int i = 0; i < categories.length; i++) {
      categories[i].order = i;
    }

    try {
      final batch = _db.batch();
      for (int i = 0; i < categories.length; i++) {
        final docRef = _db.collection('Categories').doc(categories[i].id);
        batch.update(docRef, {'SortOrder': i});
      }
      await batch.commit();

      // Pro Logging
      AppAuditService.instance.logAction(
        type: ActivityLogType.category,
        description: txt.resortedCategoriesOrder,
      );

      // Success silent or snackbar? User already sees the drag happen.
    } catch (e) {
      AppLoaders.errorSnackBar(
        title: txt.error,
        message: txt.failedToSaveOrder(e),
      );
      await fetchCategories(); // Revert on failure
    }
  }
}
