// Add this to your main screen or profile

import 'package:flutter/material.dart';

import '../../../../../localization/app_localizations.dart';
import '../../../../personalization/controllers/user_controller.dart';
import '../../../controllers/creators_controller.dart';

class FollowQuickAccess extends StatelessWidget {
  const FollowQuickAccess({super.key});

  @override
  Widget build(BuildContext context) {
    final txt = AppLocalizations.of(context);

    return FloatingActionButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          builder: (context) {
            return Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.people_outline),
                    title: Text(txt.followers),
                    onTap: () {
                      Navigator.pop(context);
                      final creatorsController = CreatorsController.instance;
                      final userId = UserController.instance.user.value.id;
                      creatorsController.showFollowersPopup(userId!, context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.group_outlined),
                    title: Text(txt.following),
                    onTap: () {
                      Navigator.pop(context);
                      final creatorsController = CreatorsController.instance;
                      final userId = UserController.instance.user.value.id;
                      creatorsController.showFollowingPopup(userId!, context);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(txt.close),
                  ),
                ],
              ),
            );
          },
        );
      },
      child: const Icon(Icons.group),
    );
  }
}
