import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../../common/widgets/texts/section_heading.dart';
import '../../../../../data/services/barcode/barcode_service.dart';
import '../../../../../utils/constants/sizes.dart';
import '../../../models/place_model.dart';

class BarcodeSection extends StatelessWidget {
  final PlaceModel place;

  const BarcodeSection({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final barcodeService = BarcodeService();
    final barcodeData = place.barcodeData.isNotEmpty
        ? place.barcodeData
        : barcodeService.generateBarcodeData(place.id);

    return Padding(
      padding: const EdgeInsets.all(AppSizes.defaultSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeading(
            // title: 'Place QR Code',
            title: AppLocalizations.of(context).placeQRCode,
            showActionButton: false,
          ),
          const SizedBox(height: AppSizes.spaceBtwItems),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Column(
                children: [
                  // Smaller rectangular barcode
                  Container(
                    width: 120, // Smaller width for rectangle
                    height: 120, // Same height for square
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: barcodeService.generateBarcodeWidget(barcodeData),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  // Scan instructions
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.qr_code_scanner,
                          color: Colors.blue,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          // 'Scan to view this place',
                          AppLocalizations.of(context).scanToView,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.blue,
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwItems),

                  // Action buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () =>
                              _shareBarcodeAsPdf(context, barcodeData),
                          icon: const Icon(Icons.share, size: 16),
                          // label: const Text('Share PDF'),
                          label: Text(AppLocalizations.of(context).sharePDF),

                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceBtwItems),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _saveBarcodeAsPdf(context, barcodeData),
                          icon: const Icon(Icons.download, size: 16),
                          // label: const Text('Save PDF'),
                          label: Text(AppLocalizations.of(context).savePDF),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareBarcodeAsPdf(
    BuildContext context,
    String barcodeData,
  ) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: true,
      );

      // Generate PDF
      final pdfBytes = await _generatePdfBytes(context, barcodeData);

      // Create temporary file
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/${_sanitizeFileName(place.title)}_qrcode.pdf',
      );
      await file.writeAsBytes(pdfBytes);

      Get.back(); // Close loading dialog

      // Share the PDF file
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: txt.qrCodeShareMessage(place.title),
          subject: txt.sharePlaceSubject(place.title),
        ),
      );
    } catch (e) {
      Get.back(); // Close loading dialog
      // final txt = AppLocalizations.of(context);
      Get.snackbar(
        txt.shareFailed,
        txt.failedToShare,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _saveBarcodeAsPdf(
    BuildContext context,
    String barcodeData,
  ) async {
    try {
      // Request storage permission with better handling
      final status = await Permission.manageExternalStorage.request();

      if (status.isPermanentlyDenied) {
        // Show dialog to open app settings
        // final txt = AppLocalizations.of(context);
        await Get.dialog(
          AlertDialog(
            title: Text(txt.permissionRequired),
            content: Text(txt.storagePermissionRequired),
            actions: [
              TextButton(onPressed: () => Get.back(), child: Text(txt.cancel)),
              TextButton(
                onPressed: () {
                  Get.back();
                  openAppSettings();
                },
                child: Text(txt.openSettings),
              ),
            ],
          ),
        );
        return;
      }

      if (!status.isGranted) {
        Get.snackbar(
          txt.permissionRequired,
          txt.pleaseGrantStoragePermission,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      // Generate PDF
      final pdfBytes = await _generatePdfBytes(context, barcodeData);

      // For Android 10+, use Downloads directory
      final directory = await getDownloadsDirectory();
      if (directory == null) {
        throw Exception('Could not access downloads directory');
        // throw Exception(txt.failed);
      }

      final filePath =
          '${directory.path}/${_sanitizeFileName(place.title)}_QR_Code.pdf';
      final file = File(filePath);

      // Check if file already exists
      if (await file.exists()) {
        Get.back(); // Close loading dialog
        await _showFileExistsDialog(context, filePath);
        return;
      }

      await file.writeAsBytes(pdfBytes);

      Get.back(); // Close loading dialog

      Get.snackbar(
        txt.success,
        txt.qrCodePdfSavedSuccessfully,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.back(); // Close loading dialog
      final txt = AppLocalizations.of(context);
      Get.snackbar(
        txt.saveFailed,
        txt.failedToSaveQRCode(e.toString()),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _showFileExistsDialog(
    BuildContext context,
    String filePath,
  ) async {
    final txt = AppLocalizations.of(context);
    await Get.dialog(
      AlertDialog(
        title: Text(txt.fileExists),
        content: Text(txt.fileExistsMessage),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text(txt.cancel)),
          TextButton(
            onPressed: () async {
              Get.back();
              await _overwriteFile(context, filePath);
            },
            child: Text(txt.overwrite),
          ),
        ],
      ),
    );
  }

  Future<void> _overwriteFile(BuildContext context, String filePath) async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final pdfBytes = await _generatePdfBytes(context, place.barcodeData);
      final file = File(filePath);
      await file.writeAsBytes(pdfBytes);

      Get.back();

      Get.snackbar(
        txt.success,
        txt.fileOverwrittenSuccessfully,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.back();
      Get.snackbar(
        txt.error,
        '${txt.failedToOverwriteFile}: $e',
        // '${txt.failedToOverwriteFile } $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<Uint8List> _generatePdfBytes(
    BuildContext context,
    String barcodeData,
  ) async {
    final pdf = pw.Document();
    final txt = AppLocalizations.of(context);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Text(
                  place.title,
                  style: pw.TextStyle(
                    fontSize: 20,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 10),

              if (place.description.isNotEmpty)
                pw.Text(
                  '${txt.description}: ${place.description}',
                  style: const pw.TextStyle(fontSize: 12),
                ),

              pw.SizedBox(height: 20),

              pw.Center(
                child: pw.Container(
                  width: 150,
                  height: 150,
                  child: pw.BarcodeWidget(
                    data: barcodeData,
                    barcode: pw.Barcode.qrCode(),
                  ),
                ),
              ),

              pw.SizedBox(height: 15),
              pw.Center(
                child: pw.Text(
                  txt.scanToViewPlace,
                  style: pw.TextStyle(
                    fontSize: 12,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return await pdf.save();
  }

  String _sanitizeFileName(String fileName) {
    return fileName
        .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
        .replaceAll(' ', '_');
  }
}
