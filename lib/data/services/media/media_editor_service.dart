import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:reviews_app/utils/constants/colors.dart';

class MediaEditorService {
  /// Crop an image file with a premium UI style.
  static Future<File?> cropImage(File imageFile, BuildContext context) async {
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      uiSettings: [
        AndroidUiSettings(
          // toolbarTitle: 'Edit Photo',
          toolbarTitle: txt.editPhoto,
          toolbarColor: Colors.black, // Premium Dark
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false,
          backgroundColor: Colors.black,
          activeControlsWidgetColor: AppColors.primaryColor,
          dimmedLayerColor: Colors.black.withValues(alpha: 0.8),
          cropFrameColor: Colors.white,
          cropGridColor: Colors.white54,
          showCropGrid: true,
          hideBottomControls: false,
        ),
        IOSUiSettings(
          // title: 'Edit Photo',
          title: txt.editPhoto,
          aspectRatioLockEnabled: false,
          resetAspectRatioEnabled: true,
          aspectRatioPickerButtonHidden: false,
          // doneButtonTitle: 'Done',
          doneButtonTitle: txt.done,
          // cancelButtonTitle: 'Cancel',
          cancelButtonTitle: txt.cancel,
        ),
      ],
    );

    if (croppedFile != null) {
      return File(croppedFile.path);
    }
    return null;
  }
}
