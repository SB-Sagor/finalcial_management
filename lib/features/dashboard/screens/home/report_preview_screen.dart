import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:printing/printing.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';

class ReportPreviewScreen extends StatelessWidget {
  final String title;
  final Future<Uint8List> Function() pdfGenerator;
  final String fileName;

  const ReportPreviewScreen({
    super.key,
    required this.title,
    required this.pdfGenerator,
    required this.fileName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
      ),
      body: FutureBuilder<Uint8List>(
        future: pdfGenerator(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: UColors.profitGreen),
                  const SizedBox(height: 16),
                  Text('report_loading'.tr, style: const TextStyle(fontSize: 13, color: Colors.grey)),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text('${'error'.tr}: ${snapshot.error}', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => (context as Element).markNeedsBuild(),
                    child: Text('retry'.tr),
                  ),
                ],
              ),
            );
          }

          final pdfData = snapshot.data!;

          return Column(
            children: [
              Expanded(
                child: PdfPreview(
                  build: (format) => pdfData,
                  allowPrinting: false,
                  allowSharing: false,
                  canChangePageFormat: false,
                  canChangeOrientation: false,
                  dynamicLayout: false,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: UColors.profitGreen),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () async {
                            await Printing.layoutPdf(
                              onLayout: (format) async => pdfData,
                            );
                          },
                          icon: const Icon(Iconsax.printer, color: UColors.profitGreen, size: 20),
                          label: Text('print_save_pdf'.tr, style: const TextStyle(color: UColors.profitGreen, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: UColors.profitGreen,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () async {
                            await Printing.sharePdf(
                              bytes: pdfData,
                              filename: fileName,
                            );
                          },
                          icon: const Icon(Iconsax.share, color: Colors.white, size: 20),
                          label: Text('share_pdf'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

