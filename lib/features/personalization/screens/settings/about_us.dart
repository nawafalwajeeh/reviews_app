import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:get/get.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(isArabic ? 'هوية التطبيق' : 'App Identity'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header section
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Iconsax.mask,
                        size: 50,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceBtwItems),
                    Text(
                      'Taiz Guide دليل تعز',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    Text(
                      isArabic
                          ? 'اكتشف، شارك، وقيّم'
                          : 'Discover, Share, and Rate',
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium!.apply(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Mission section
              _buildSection(
                context,
                isArabic ? 'مهمتنا' : 'Our Mission',
                isArabic
                    ? 'مهمتنا هي تمكين المستخدمين من العثور على أفضل الأماكن والخدمات من خلال مراجعات حقيقية وتوصيات موثوقة من المجتمع.'
                    : 'Our mission is to empower users to find the best places and services through authentic reviews and trusted community recommendations.',
                Iconsax.flag,
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Benefits section
              Text(
                isArabic ? 'لماذا تستخدم تطبيقنا؟' : 'Why use our app?',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              _buildBenefitItem(
                context,
                isArabic ? 'توصيات ذكية' : 'Smart Recommendations',
                isArabic
                    ? 'نظام ذكي يقترح لك الأماكن بناءً على اهتماماتك.'
                    : 'Intelligent system suggests places based on your interests.',
                Iconsax.magic_star,
              ),
              _buildBenefitItem(
                context,
                isArabic ? 'مجتمع موثوق' : 'Trusted Community',
                isArabic
                    ? 'تواصل مع منشئي محتوى حقيقيين وتابع مراجعاتهم.'
                    : 'Connect with real creators and follow their reviews.',
                Iconsax.people,
              ),
              _buildBenefitItem(
                context,
                isArabic ? 'حفظ المفضلات' : 'Smart Wishlist',
                isArabic
                    ? 'احفظ الأماكن التي تعجبك للعودة إليها لاحقاً بسهولة.'
                    : 'Save places you love to easily return to them later.',
                Iconsax.heart,
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Future section
              _buildSection(
                context,
                isArabic ? 'ماذا يمكنك أن تفعل؟' : 'What can you do?',
                isArabic
                    ? 'يمكنك إضافة أماكن جديدة، كتابة مراجعات، نشر صور وفيديوهات، وبناء سمعتك كمنشئ محتوى موثوق في منطقتك.'
                    : 'You can add new places, write reviews, post photos and videos, and build your reputation as a trusted creator in your area.',
                Iconsax.edit,
              ),

              const SizedBox(height: AppSizes.spaceBtwSections),
              Center(
                child: Text(
                  isArabic ? 'الإصدار 1.0.0' : 'Version 1.0.0',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    String description,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primaryColor, size: 28),
            const SizedBox(width: AppSizes.spaceBtwItems),
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
        const SizedBox(height: AppSizes.spaceBtwItems),
        Text(
          description,
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.justify,
        ),
      ],
    );
  }

  Widget _buildBenefitItem(
    BuildContext context,
    String title,
    String description,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.spaceBtwItems),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 20),
          ),
          const SizedBox(width: AppSizes.spaceBtwItems),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(description, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
