import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/data/repositories/user/user_repository.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/utils/popups/full_screen_loader.dart';
import 'package:reviews_app/utils/popups/loaders.dart';
import 'package:reviews_app/utils/constants/image_strings.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/features/personalization/screens/wallet/widgets/recharge_success_dialog.dart';

class WalletController extends GetxController {
  static WalletController get instance => Get.find();

  final idCodeController = TextEditingController();
  final amountController = TextEditingController();
  GlobalKey<FormState> rechargeFormKey = GlobalKey<FormState>();

  final RxDouble balance = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    balance.value = UserController.instance.user.value.balance;
    // Update balance when user data changes
    ever(UserController.instance.user, (user) {
      balance.value = user.balance;
    });
  }

  Future<void> rechargeAccount() async {
    try {
      // Start Loading
      AppFullScreenLoader.openLoadingDialog(
        AppLocalizations.of(Get.context!).processing,
        AppImages.docerAnimation,
      );

      // Form Validation
      if (!rechargeFormKey.currentState!.validate()) {
        AppFullScreenLoader.stopLoading();
        return;
      }

      final double amount =
          double.tryParse(amountController.text.trim()) ?? 0.0;
      if (amount <= 0) {
        AppFullScreenLoader.stopLoading();
        AppLoaders.warningSnackBar(
          title: AppLocalizations.of(Get.context!).warning,
          message: 'Please enter a valid amount',
        );
        return;
      }

      // Simulate API/Payment process
      await Future.delayed(const Duration(seconds: 2));

      // Update Firestore
      final newBalance = UserController.instance.user.value.balance + amount;
      await UserRepository.instance.updateSingleField({'Balance': newBalance});

      // Update Local State
      UserController.instance.user.value.balance = newBalance;
      UserController.instance.user.refresh();
      balance.value = newBalance;

      AppFullScreenLoader.stopLoading();

      // Clear fields
      idCodeController.clear();
      amountController.clear();

      // Show Success Dialog (To be implemented)
      _showSuccessDialog(amount);
    } catch (e) {
      AppFullScreenLoader.stopLoading();
      AppLoaders.errorSnackBar(
        title: AppLocalizations.of(Get.context!).ohSnap,
        message: e.toString(),
      );
    }
  }

  void _showSuccessDialog(double amount) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: RechargeSuccessDialog(amount: amount, balance: balance.value),
      ),
      barrierDismissible: false,
    );
  }
}
