import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/data/models/invoice_model.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/utils/helpers/whatsapp_helper.dart';
import '../controllers/invoice_controller.dart';

class InvoicePreviewScreen extends StatefulWidget {
  final InvoiceModel? invoiceOverride;

  const InvoicePreviewScreen({super.key, this.invoiceOverride});

  @override
  State<InvoicePreviewScreen> createState() => _InvoicePreviewScreenState();
}

class _InvoicePreviewScreenState extends State<InvoicePreviewScreen> {
  final InvoiceController controller = Get.find<InvoiceController>();
  late String _activeFormat;

  @override
  void initState() {
    super.initState();
    // Default to the invoice's saved language or current controller setting
    _activeFormat = widget.invoiceOverride?.memoLanguage ?? controller.memoLanguage.value;
  }

  @override
  Widget build(BuildContext context) {
    final invoice = widget.invoiceOverride ?? controller.currentInvoice.value;
    final isEn = _activeFormat == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text('invoice_preview_title'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Get.back(),
        ),
        actions: [
          // Live Format Switcher Pill
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: isEn ? UColors.accentBlue.withValues(alpha: 0.15) : UColors.profitGreen.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isEn ? UColors.accentBlue : UColors.profitGreen, width: 1.2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                setState(() {
                  _activeFormat = isEn ? 'bn' : 'en';
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.translate, size: 14, color: isEn ? UColors.accentBlue : UColors.profitGreen),
                    const SizedBox(width: 5),
                    Text(
                      isEn ? 'English' : 'বাংলা',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isEn ? UColors.accentBlue : UColors.profitGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        elevation: 0,
      ),
      body: FutureBuilder<Uint8List>(
        key: ValueKey('pdf_$_activeFormat'),
        future: controller.generatePdfData(langOverride: _activeFormat, invoiceOverride: invoice),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: UColors.profitGreen));
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.red),
                    const SizedBox(height: 12),
                    Text('মেমো তৈরি হতে সমস্যা হয়েছে: ${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => setState(() {}),
                      child: Text('retry'.tr),
                    ),
                  ],
                ),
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Direct WhatsApp Memo Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF25D366), // WhatsApp Brand Green
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () async {
                            final clientName = invoice?.clientName ??
                                (controller.clientNameController.text.trim().isEmpty
                                    ? (isEn ? 'Valued Customer' : 'সম্মানিত গ্রাহক')
                                    : controller.clientNameController.text.trim());
                            final phone = invoice?.clientPhone ?? controller.clientPhoneController.text.trim();
                            final itemName = invoice?.itemName ??
                                (controller.itemNameController.text.trim().isEmpty
                                    ? (isEn ? 'Construction Material' : 'নির্মাণ সামগ্রী')
                                    : controller.itemNameController.text.trim());

                            final rate = invoice?.rate ?? (double.tryParse(controller.rateController.text.trim()) ?? 0.0);
                            final qty = invoice?.quantity ?? (double.tryParse(controller.quantityController.text.trim()) ?? 0.0);
                            final truckCount = invoice?.truckCount ?? (int.tryParse(controller.truckCountController.text.trim()) ?? 1);
                            final totalTransport = invoice?.totalTransportFare ?? (truckCount * (double.tryParse(controller.perTruckFareController.text.trim()) ?? 0.0));
                            final paid = invoice?.paidAmount ?? (double.tryParse(controller.paidAmountController.text.trim()) ?? 0.0);
                            final grandTotal = invoice?.grandTotal ?? controller.grandTotal.value;
                            final remainingDue = invoice?.remainingDue ?? controller.remainingDue.value;

                            final invNumber = invoice?.id ?? (controller.currentInvoiceId.isNotEmpty ? controller.currentInvoiceId : 'BB-INV');

                            await WhatsAppHelper.sendInvoiceMemo(
                              phone: phone,
                              clientName: clientName,
                              invoiceNumber: invNumber,
                              itemName: itemName,
                              quantity: qty,
                              rate: rate,
                              truckCount: truckCount,
                              transportFare: totalTransport,
                              grandTotal: grandTotal,
                              paidAmount: paid,
                              dueAmount: remainingDue,
                              unitType: invoice?.unitType ?? controller.selectedUnitType.value,
                              deliverySite: invoice?.deliverySite ?? controller.deliverySiteController.text.trim(),
                              truckNumber: invoice?.truckNumber ?? controller.truckNumberController.text.trim(),
                              driverName: invoice?.driverName ?? controller.driverNameController.text.trim(),
                              unloadingCost: invoice?.unloadingCost ?? (double.tryParse(controller.unloadingCostController.text.trim()) ?? 0.0),
                              discountAmount: invoice?.discountAmount ?? (double.tryParse(controller.discountAmountController.text.trim()) ?? 0.0),
                              memoLanguage: _activeFormat,
                            );
                          },
                          icon: const Icon(Iconsax.message_notif, size: 20),
                          label: Text(
                            'send_memo_whatsapp'.tr,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Print & Share row
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                side: const BorderSide(color: UColors.profitGreen),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () async {
                                await Printing.layoutPdf(
                                  onLayout: (format) async => pdfData,
                                );
                              },
                              icon: const Icon(Iconsax.printer, color: UColors.profitGreen, size: 18),
                              label: Text('print_save_pdf'.tr, style: const TextStyle(color: UColors.profitGreen, fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: UColors.profitGreen,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              onPressed: () async {
                                final invId = invoice?.id ?? (controller.currentInvoiceId.isNotEmpty ? controller.currentInvoiceId : "invoice");
                                await Printing.sharePdf(
                                  bytes: pdfData,
                                  filename: '${invId}_$_activeFormat.pdf',
                                );
                              },
                              icon: const Icon(Iconsax.share, color: Colors.white, size: 18),
                              label: Text('share_pdf'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            ),
                          ),
                        ],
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
