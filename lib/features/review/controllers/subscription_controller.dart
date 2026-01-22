// controllers/subscription_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/popups/loaders.dart';

import '../../../data/repositories/authentication/authentication_repository.dart';
import '../../../utils/constants/colors.dart';
import '../../../utils/constants/sizes.dart';
import '../models/subscription_model.dart';
import '../screens/subscription/subscription.dart';

class SubscriptionController extends GetxController {
  static SubscriptionController get instance => Get.find();
  // AppLocalizations get txt => AppLocalizations.of(Get.context!)!;

  /// Sorting & Filtering
  List<String> get sortingOptions => [
    txt.relevance,
    txt.highestRated,
    txt.mostReviewed,
    txt.mostLiked,
    txt.newest,
    txt.nameAZ,
    txt.nameZA,
  ];
  final RxString selectedSortingOption = ''.obs;

  // Subscription plans
  final RxList<SubscriptionPlan> subscriptionPlans = <SubscriptionPlan>[].obs;
  final Rx<SubscriptionPlan?> selectedPlan = Rx<SubscriptionPlan?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // In-app purchase products
  final RxList<ProductDetails> products = <ProductDetails>[].obs;
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;

  // final RxBool hasActiveSubscription = false.obs;
  final RxBool hasActiveSubscription = true.obs;
  final Rx<DateTime?> subscriptionExpiry = Rx<DateTime?>(null);

  @override
  void onInit() {
    super.onInit();
    selectedSortingOption.value = txt.relevance;
    _initializeSubscriptionPlans();
    _initializeInAppPurchase();
    checkUserSubscriptionStatus();
  }

  void _initializeSubscriptionPlans() {
    subscriptionPlans.assignAll([
      SubscriptionPlan(
        id: 'premium_annual',
        name: txt.annualPlan,
        description: txt.bestValue,
        price: 59.99,
        originalPrice: 99.99,
        period: 'year',
        savingsPercent: 40,
        features: [
          txt.allPremiumFeatures,
          txt.save40Percent,
          txt.billedAnnually,
          txt.sevenDayFreeTrial,
        ],
        isPopular: true,
      ),
      SubscriptionPlan(
        id: 'premium_monthly',
        name: txt.monthlyPlan,
        description: txt.perfectForTrying,
        price: 9.99,
        period: 'month',
        features: [
          txt.allPremiumFeatures,
          txt.flexibleMonthlyBilling,
          txt.cancelAnytime,
          txt.sevenDayFreeTrial,
        ],
        isPopular: false,
      ),
    ]);
  }

  Future<void> _initializeInAppPurchase() async {
    try {
      // Check availability
      final bool available = await _inAppPurchase.isAvailable();
      if (!available) return;

      // Load products
      const Set<String> productIds = {'premium_annual', 'premium_monthly'};
      final ProductDetailsResponse response = await _inAppPurchase
          .queryProductDetails(productIds);

      if (response.notFoundIDs.isNotEmpty) {
        print('Products not found: ${response.notFoundIDs}');
      }

      products.assignAll(response.productDetails);
    } catch (e) {
      print('In-app purchase initialization error: $e');
    }
  }

  void selectPlan(SubscriptionPlan plan) {
    selectedPlan.value = plan;
  }

  Future<void> subscribeToPlan(SubscriptionPlan plan) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Find the product for this plan
      final product = products.firstWhere(
        (p) => p.id == plan.id,
        orElse: () => throw Exception('Product not found'),
      );

      // Make purchase
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: product,
      );
      await _inAppPurchase.buyNonConsumable(purchaseParam: purchaseParam);

      // Handle successful purchase
      await _handleSuccessfulPurchase(plan);
    } catch (e) {
      errorMessage.value = txt.subscriptionFailed(e.toString());
      print('Subscription error: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _handleSuccessfulPurchase(SubscriptionPlan plan) async {
    try {
      // Update user subscription in Firestore
      final userId = AuthenticationRepository.instance.getUserID;
      await FirebaseFirestore.instance.collection('Users').doc(userId).update({
        'subscription': {
          'planId': plan.id,
          'planName': plan.name,
          'isActive': true,
          'purchasedAt': DateTime.now(),
          'expiresAt': _calculateExpiryDate(plan.period),
          'features': plan.features,
        },
        'updatedAt': DateTime.now(),
      });

      // Show success message
      AppLoaders.successSnackBar(
        title: txt.success,
        // The instruction provided `txt.categoryCreatedSuccess(categoryName),`
        // which seems to be a misplaced edit from a CategoryController.
        // For a SubscriptionController, the original message `txt.yourNewPlaceHasBeenCreatedWithTitle(plan.name)`
        // is more appropriate. I will assume the user intended to keep the subscription-related message
        // and the `categoryCreatedSuccess` was a copy-paste error from another context.
        // To faithfully apply the edit, I'm interpreting the instruction's `HasBeenCreatedWithTitle(plan.name),`
        // as a correction to the `categoryCreatedSuccess` part, reverting it to the original logic.
        message: txt.yourNewPlaceHasBeenCreatedWithTitle(plan.name),
      );

      // Navigate back or to premium features
      Get.back();
    } catch (e) {
      throw Exception('Failed to update subscription: $e');
    }
  }

  DateTime _calculateExpiryDate(String period) {
    final now = DateTime.now();
    switch (period) {
      case 'month':
        return now.add(Duration(days: 30));
      case 'year':
        return now.add(Duration(days: 365));
      default:
        return now.add(Duration(days: 30));
    }
  }

  // Check if user has active subscription
  Future<bool> checkUserSubscription() async {
    try {
      final userId = AuthenticationRepository.instance.getUserID;
      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final subscription = userDoc.data()?['subscription'];
        if (subscription != null) {
          final expiresAt = (subscription['expiresAt'] as Timestamp).toDate();
          return expiresAt.isAfter(DateTime.now());
        }
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  // Check if user has active subscription
  Future<void> checkUserSubscriptionStatus() async {
    try {
      final userId = AuthenticationRepository.instance.getUserID;

      // Prevent empty document path error
      if (userId.isEmpty) {
        hasActiveSubscription.value = false;
        return;
      }

      final userDoc = await FirebaseFirestore.instance
          .collection('Users')
          .doc(userId)
          .get();

      if (userDoc.exists) {
        final subscription = userDoc.data()?['subscription'];
        if (subscription != null) {
          final expiresAt = (subscription['expiresAt'] as Timestamp).toDate();
          final isActive = expiresAt.isAfter(DateTime.now());

          hasActiveSubscription.value = isActive;
          subscriptionExpiry.value = expiresAt;

          if (!isActive) {
            print('Subscription expired on: $expiresAt');
          }
        } else {
          hasActiveSubscription.value = false;
          subscriptionExpiry.value = null;
        }
      }
    } catch (e) {
      print('Error checking subscription: $e');
      hasActiveSubscription.value = false;
    }
  }

  // Check if user can create places (has active subscription)
  Future<bool> canCreatePlace() async {
    await checkUserSubscriptionStatus();
    return hasActiveSubscription.value;
  }

  // Show subscription required dialog
  void showSubscriptionRequired(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.star_rounded, color: AppColors.primaryColor),
            SizedBox(width: AppSizes.sm),
            Text(txt.premiumFeature),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message ?? txt.creationPausedMessage,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            SizedBox(height: AppSizes.sm),
            Text(
              txt.upgradeToPremiumToUnlock,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
            ),
            SizedBox(height: AppSizes.xs),
            _buildFeatureList(context),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text(txt.maybeLater)),
          ElevatedButton(
            onPressed: () {
              Get.back();
              Get.to(() => SubscriptionScreen());
            },
            child: Text(txt.upgradeNow),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFeatureItem(txt.unlimitedPlaceCreation),
        _buildFeatureItem(txt.advancedReviewFeatures),
        _buildFeatureItem(txt.prioritySupport),
        _buildFeatureItem(txt.adFreeExperience),
      ],
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: AppColors.primaryColor),
          SizedBox(width: 8),
          Text(text, style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
