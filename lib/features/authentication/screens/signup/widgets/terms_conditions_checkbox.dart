import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/authentication/controllers/signup/signup_controller.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/helpers/helper_functions.dart';

class TermsAndConditionsCheckbox extends StatelessWidget {
  const TermsAndConditionsCheckbox({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = SignupController.instance;
    final dark = AppHelperFunctions.isDarkMode(context);
    final locale = AppLocalizations.of(context);

    return Row(
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: Obx(
            () => Checkbox(
              value: controller.privacyPolicy.value,
              onChanged: (value) => controller.privacyPolicy.value =
                  !controller.privacyPolicy.value,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.spaceBtwItems),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${locale.iAgreeTo} ',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TextSpan(
                  text: '${locale.privacyPolicy} ',
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => _showLegalPopup(
                      context,
                      locale.privacyPolicy,
                      _getPrivacyPolicyText(context),
                    ),
                  style: Theme.of(context).textTheme.bodyMedium!.apply(
                    color: dark ? AppColors.white : AppColors.primaryColor,
                    decoration: TextDecoration.underline,
                    decorationColor: dark
                        ? AppColors.white
                        : AppColors.primaryColor,
                  ),
                ),
                TextSpan(
                  text: '${locale.and} ',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                TextSpan(
                  text: locale.termsOfUse,
                  recognizer: TapGestureRecognizer()
                    ..onTap = () => _showLegalPopup(
                      context,
                      locale.termsOfUse,
                      _getTermsOfUseText(context),
                    ),
                  style: Theme.of(context).textTheme.bodyMedium!.apply(
                    color: dark ? AppColors.white : AppColors.primaryColor,
                    decoration: TextDecoration.underline,
                    decorationColor: dark
                        ? AppColors.white
                        : AppColors.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showLegalPopup(BuildContext context, String title, String content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.75,
        decoration: BoxDecoration(
          color: AppHelperFunctions.isDarkMode(context)
              ? AppColors.dark
              : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  content,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.justify,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPrivacyPolicyText(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    return isArabic
        ? "سياسة الخصوصية لـ تطبيق المراجعات...\n\nنحن نحترم خصوصيتك ونلتزم بحماية بياناتك الشخصية. يوضح هذا المستند كيف نجمع ونستخدم ونحمي معلوماتك عند استخدام تطبيقنا.\n\n1. جمع المعلومات: نجمع المعلومات التي تقدمها عند إنشاء حساب، مثل الاسم والبريد الإلكتروني.\n2. استخدام المعلومات: نستخدم بياناتك لتحسين خدماتنا وتخصيص تجربتك.\n3. حماية البيانات: نستخدم معايير أمان عالية لحماية معلوماتك من الوصول غير المصرح به.\n4. مشاركة البيانات: لا نشارك بياناتك مع أطراف ثالثة دون موافقتك الصريحة."
        : "Privacy Policy for Reviews App...\n\nWe respect your privacy and are committed to protecting your personal data. This document explains how we collect, use, and safeguard your information when you use our application.\n\n1. Information Collection: We collect information you provide when creating an account, such as name and email.\n2. Use of Information: We use your data to improve our services and personalize your experience.\n3. Data Protection: We use high security standards to protect your information from unauthorized access.\n4. Data Sharing: We do not share your data with third parties without your explicit consent.";
  }

  String _getTermsOfUseText(BuildContext context) {
    final isArabic = Get.locale?.languageCode == 'ar';
    return isArabic
        ? "شروط الاستخدام لـ تطبيق المراجعات...\n\nباستخدامك لهذا التطبيق، فإنك توافق على الالتزام بالشروط والأحكام التالية:\n\n1. السلوك المقبول: يجب عليك استخدام التطبيق بطريقة قانونية وأخلاقية.\n2. المحتوى: أنت مسؤول عن أي محتوى تنشره على التطبيق.\n3. الحساب: يجب عليك الحفاظ على سرية معلومات حسابك.\n4. التغييرات: نحتفظ بالحق في تعديل هذه الشروط في أي وقت."
        : "Terms of Use for Reviews App...\n\nBy using this application, you agree to abide by the following terms and conditions:\n\n1. Acceptable Behavior: You must use the app in a legal and ethical manner.\n2. Content: You are responsible for any content you post on the app.\n3. Account: You must maintain the confidentiality of your account information.\n4. Changes: We reserve the right to modify these terms at any time.";
  }
}
