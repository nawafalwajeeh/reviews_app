import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:reviews_app/common/widgets/appbar/appbar.dart';
import 'package:reviews_app/utils/constants/sizes.dart';
import 'package:reviews_app/utils/validators/validation.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import '../../../controllers/update_user_data_controller.dart';

class ChangeBio extends StatelessWidget {
  const ChangeBio({super.key});

  @override
  Widget build(BuildContext context) {
    // Put controller if not exists. We might reuse UpdateNameController logic or create new
    final controller = Get.put(UpdateUserDataController());

    return Scaffold(
      appBar: CustomAppBar(
        showBackArrow: true,
        title: Text(
          AppLocalizations.of(context).changeBio,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(
                context,
              ).bioDescription, // "Use this specifically for what you do, etc"
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            Form(
              key: controller.updateBioFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.bioController,
                    validator: (value) =>
                        AppValidator.validateEmptyText('Bio', value),
                    expands: false,
                    maxLines: 4,
                    maxLength: 150, // Reasonable limit for a bio
                    decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).bio,
                      prefixIcon: const Icon(Iconsax.info_circle),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => controller.updateBio(),
                child: Text(AppLocalizations.of(context).save),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
