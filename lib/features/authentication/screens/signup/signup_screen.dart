import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/common/widgets/login_signup/form_divider.dart';
import 'package:reviews_app/common/widgets/login_signup/social_button.dart';
import 'package:reviews_app/features/authentication/screens/signup/widgets/signup_form.dart';
// import 'package:reviews_app/utils/constants/colors.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
// import 'package:reviews_app/utils/constants/text_strings.dart';
// import 'package:reviews_app/utils/helpers/helper_functions.dart';
import '../../../../localization/app_localizations.dart';
import '../../../../common/widgets/animations/fade_in_slide.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(showBackArrow: true),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Title
              FadeInSlide(
                duration: const Duration(milliseconds: 600),
                child: Text(
                  AppLocalizations.of(context).signupTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Form
              const FadeInSlide(
                delay: Duration(milliseconds: 150),
                duration: Duration(milliseconds: 600),
                child: SignupForm(),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Divider
              FadeInSlide(
                delay: const Duration(milliseconds: 300),
                duration: const Duration(milliseconds: 600),
                child: FormDivider(
                  dividerText: AppLocalizations.of(
                    context,
                  ).orSignUpWith.capitalize!,
                ),
              ),
              const SizedBox(height: AppSizes.spaceBtwSections),

              /// Social Buttons
              // AppSocialButton(),
              const FadeInSlide(
                delay: Duration(milliseconds: 450),
                duration: Duration(milliseconds: 600),
                child: AppSocialButton(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
