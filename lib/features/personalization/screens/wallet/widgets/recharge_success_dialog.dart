import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/localization/app_localizations.dart';

class RechargeSuccessDialog extends StatelessWidget {
  final double amount;
  final double balance;

  const RechargeSuccessDialog({
    super.key,
    required this.amount,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSizes.lg),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(AppSizes.cardRadiusLg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Close button at top right
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: () => Get.back(),
              icon: const Icon(Icons.close),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(AppSizes.lg),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Iconsax.tick_circle5,
              color: Colors.green,
              size: 80,
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwSections),

          Text(
            txt.done,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          Text(
            txt.feedYourAccount,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),

          Text(
            '${txt.balance}: ${balance.toStringAsFixed(0)} YER',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSizes.spaceBtwSections),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.back(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                side: const BorderSide(color: Colors.green),
              ),
              child: Text(txt.done),
            ),
          ),
        ],
      ),
    );
  }
}
