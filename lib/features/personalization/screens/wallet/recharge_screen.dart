import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/features/personalization/controllers/user_controller.dart';
import 'package:reviews_app/features/personalization/controllers/wallet_controller.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/validators/validation.dart';
import 'package:reviews_app/localization/app_localizations.dart';

class RechargeScreen extends StatelessWidget {
  const RechargeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure WalletController is initialized
    final controller = Get.put(WalletController());
    final txt = AppLocalizations.of(context);

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          txt.feedYourAccount,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Profile & Status Header (Matching screenshot 1)
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundImage: NetworkImage(
                      UserController.instance.user.value.profilePicture,
                    ),
                    backgroundColor: AppColors.primaryColor.withValues(
                      alpha: 0.1,
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceBtwItems),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UserController.instance.user.value.fullName,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.green,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            txt.ready,
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              // Wallet Balance Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSizes.lg),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryColor.withValues(alpha: 0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      txt.balance,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Obx(
                      () => Text(
                        '${controller.balance.value.toStringAsFixed(0)} YER',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 32,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              // Form Section
              Container(
                padding: const EdgeInsets.all(AppSizes.md),
                decoration: BoxDecoration(
                  color: Get.isDarkMode
                      ? AppColors.darkerGrey
                      : AppColors.light,
                  borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
                  border: Border.all(color: AppColors.grey),
                ),
                child: Form(
                  key: controller.rechargeFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        txt.identificationCode,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSizes.sm),
                      TextFormField(
                        controller: controller.idCodeController,
                        validator: (value) => AppValidator.validateEmptyText(
                          txt.identificationCode,
                          value,
                        ),
                        decoration: InputDecoration(
                          hintText: '---- ---- ----',
                          prefixIcon: const Icon(Iconsax.personalcard),
                          fillColor: Get.isDarkMode
                              ? AppColors.dark
                              : AppColors.white,
                          filled: true,
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceBtwItems),

                      Text(
                        txt.amount,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSizes.sm),
                      TextFormField(
                        controller: controller.amountController,
                        keyboardType: TextInputType.number,
                        validator: (value) =>
                            AppValidator.validateEmptyText(txt.amount, value),
                        decoration: InputDecoration(
                          hintText: '0.00 YER',
                          prefixIcon: const Icon(Iconsax.money_2),
                          fillColor: Get.isDarkMode
                              ? AppColors.dark
                              : AppColors.white,
                          filled: true,
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceBtwSections),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => controller.rechargeAccount(),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSizes.md,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSizes.cardRadiusMd,
                              ),
                            ),
                          ),
                          child: Text(txt.addAmountToAccount),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              // Payment Methods (Matched to screenshot 2)
              Text(
                txt.rechargeInstructions,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),

              _buildPaymentMethodTile(
                context,
                title: txt.kuraimi,
                subtitle: 'Bank transfers & agent deposits',
                icon: Iconsax.bank,
                color: Colors.blue,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              _buildPaymentMethodTile(
                context,
                title: txt.jawal,
                subtitle: 'Mobile wallet & quick pay',
                icon: Iconsax.mobile,
                color: Colors.orange,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? AppColors.darkerGrey
            : AppColors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusMd),
        border: Border.all(color: AppColors.grey.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: AppSizes.spaceBtwItems),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.labelMedium),
              ],
            ),
          ),
          const Icon(Iconsax.arrow_right_3, size: 18),
        ],
      ),
    );
  }
}
