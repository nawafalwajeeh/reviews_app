import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../data/services/category/category_translation_service.dart';
import '../../../data/services/category/category_formatter.dart';

class CategoryModel {
  String id;
  String name;
  String nameAr; // Content in Arabic
  String nameEn; // Content in English
  String singularNameAr; // Singular form in Arabic
  String singularNameEn; // Singular form in English
  String image;
  String parentId;
  bool isFeatured;
  String iconKey;
  String gradientKey;
  int iconColorValue;
  final String? userId;
  int order; // For drag & drop sorting
  bool isVisible; // New visibility field
  DateTime? createdAt;
  DateTime? updatedAt;

  CategoryModel({
    required this.id,
    required this.name,
    this.nameAr = '',
    this.nameEn = '',
    this.singularNameAr = '',
    this.singularNameEn = '',
    required this.image,
    required this.isFeatured,
    this.parentId = '',
    this.userId = '',
    this.iconKey = 'default_icon',
    this.gradientKey = 'default_gradient',
    this.iconColorValue = 0xFFFFFFFF,
    this.order = 0,
    this.isVisible = true,
  });

  /// Empty Helper Function
  static CategoryModel empty() => CategoryModel(
    id: '',
    name: '',
    nameAr: '',
    nameEn: '',
    singularNameAr: '',
    singularNameEn: '',
    image: '',
    isFeatured: false,
    iconKey: '',
    gradientKey: '',
    iconColorValue: 0xFFFFFFFF,
    order: 0,
    isVisible: true,
  );

  /// Get localized name (requires BuildContext)
  /// checks NameAr/NameEn first, then falls back to TranslationService
  String getName(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == 'ar' && nameAr.isNotEmpty) return nameAr;
    if (locale == 'en' && nameEn.isNotEmpty) return nameEn;

    // Fallback to old dynamic translation if DB fields empty
    return CategoryTranslationService().getTranslatedNameInContext(
      name,
      context,
    );
  }

  /// Get localized singular name (requires BuildContext)
  /// checks SingularNameAr/SingularNameEn first, then falls back to CategoryFormatter
  String getSingularName(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == 'ar' && singularNameAr.isNotEmpty) return singularNameAr;
    if (locale == 'en' && singularNameEn.isNotEmpty) return singularNameEn;

    // Fallback to old plural-to-singular logic
    final pluralName = getName(context);
    return CategoryFormatter.getLocalizedSingularNameInContext(
      pluralName,
      context,
    );
  }

  /// Create a copy with a localized name (useful for UI)
  CategoryModel copyWith({
    String? id,
    String? name,
    String? nameAr,
    String? nameEn,
    String? singularNameAr,
    String? singularNameEn,
    String? image,
    String? parentId,
    bool? isFeatured,
    String? iconKey,
    String? gradientKey,
    int? iconColorValue,
    String? userId,
    String? localizedName,
    bool? isVisible,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      nameEn: nameEn ?? this.nameEn,
      singularNameAr: singularNameAr ?? this.singularNameAr,
      singularNameEn: singularNameEn ?? this.singularNameEn,
      userId: userId ?? this.userId,
      image: image ?? this.image,
      parentId: parentId ?? this.parentId,
      isFeatured: isFeatured ?? this.isFeatured,
      iconKey: iconKey ?? this.iconKey,
      gradientKey: gradientKey ?? this.gradientKey,
      iconColorValue: iconColorValue ?? this.iconColorValue,
      order: order,
      isVisible: isVisible ?? this.isVisible,
    );
  }

  /// Convert Model to json structure so that you can store data in Firestore
  Map<String, dynamic> toJson() => {
    'Name': name,
    'NameAr': nameAr,
    'NameEn': nameEn,
    'SingularNameAr': singularNameAr,
    'SingularNameEn': singularNameEn,
    'Image': image,
    'ParentId': parentId,
    'UserId': userId,
    'IsFeatured': isFeatured,
    'IconKey': iconKey,
    'GradientKey': gradientKey,
    'IconColorValue': iconColorValue,
    'SortOrder': order,
    'IsVisible': isVisible,
  };

  /// Map json oriented document snapshot from Firestore to CategoryModel
  factory CategoryModel.fromSnapshot(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    if (document.data() != null) {
      final data = document.data()!;

      // Map Json Record to the Model
      return CategoryModel(
        id: document.id,
        name: data['Name'] ?? data['name'] ?? '',
        nameAr: data['NameAr'] ?? '',
        nameEn: data['NameEn'] ?? '',
        singularNameAr: data['SingularNameAr'] ?? '',
        singularNameEn: data['SingularNameEn'] ?? '',
        image: data['Image'] ?? '',
        parentId: data['ParentId'] ?? '',
        userId: data['UserId'] ?? '',
        isFeatured: data['IsFeatured'] ?? false,
        iconKey: data['IconKey'] ?? '',
        gradientKey: data['GradientKey'] ?? '',
        // Ensure color value is retrieved as an int
        iconColorValue: (data['IconColorValue'] is int)
            ? data['IconColorValue']
            : 0xFFFFFFFF,
        order: data['SortOrder'] ?? 0,
        isVisible: data['IsVisible'] ?? true,
      );
    } else {
      return CategoryModel.empty();
    }
  }
}
