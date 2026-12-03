import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:iconsax/iconsax.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../data/models/person_model.dart';
import '../../../utils/constraints/u_colors.dart';
import '../../../utils/helpers/statement_pdf_helper.dart';
import '../../../utils/helpers/whatsapp_helper.dart';

class StatementPreviewScreen extends StatefulWidget {
  final PersonModel person;
  final List<Map<String, dynamic>> entries;
  final double totalBilled;
  final double totalPaid;
  final double netDue;
  final String initialLanguage;

  const StatementPreviewScreen({
    super.key,
    required this.person,
    required this.entries,
    required this.totalBilled,
    required this.totalPaid,
    required this.netDue,
    this.initialLanguage = 'bn',
  });

  @override
  State<StatementPreviewScreen> createState() => _StatementPreviewScreenState();
}

class _StatementPreviewScreenState extends State<StatementPreviewScreen> {
  late String _activeFormat;

  @override
  void initState() {
    super.initState();
    _activeFormat = widget.initialLanguage;
  }

  @override
  Widget build(BuildContext context) {
    final isEn = _activeFormat == 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEn ? 'Account Statement Preview' : 'হিসাব বিবরণী প্রিভিউ',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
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
        key: ValueKey('stmt_pdf_$_activeFormat'),
        future: StatementPdfHelper.generateStatementPdf(
          person: widget.person,
          entries: widget.entries,
          totalBilled: widget.totalBilled,
          totalPaid: widget.totalPaid,
          netDue: widget.netDue,
          language: _activeFormat,
        ),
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
                    Text('স্টেটমেন্ট তৈরি করতে সমস্যা হয়েছে: ${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => setState(() {}),
                      child: const Text('আবার চেষ্টা করুন'),
                    ),
                  ],
                ),
              ),
            );
          }

          final pdfData = snapshot.data;
          if (pdfData == null) {
            return const Center(child: Text('স্টেটমেন্ট লোড করা যায়নি।'));
          }

          return PdfPreview(
            build: (format) => pdfData,
            canChangeOrientation: false,
            canChangePageFormat: false,
            canDebug: false,
            actions: [
              // WhatsApp Share Action
              PdfPreviewAction(
                icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.black),
                onPressed: (context, buildFn, pageFormat) async {
                  if (widget.person.phone.isNotEmpty) {
                    await WhatsAppHelper.sendStatementSummary(
                      phone: widget.person.phone,
                      clientName: widget.person.name,
                      totalBilled: widget.totalBilled,
                      totalPaid: widget.totalPaid,
                      netDue: widget.netDue,
                      recentEntries: widget.entries,
                      language: _activeFormat,
                    );
                  } else {
                    Get.snackbar(
                      'সতর্কবার্তা',
                      'কাস্টমারের মোবাইল নম্বর নেই।',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.orange,
                      colorText: Colors.white,
                    );
                  }
                },
              ),
            ],
            pdfFileName: 'Statement_${widget.person.name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_').replaceAll(' ', '_')}_$_activeFormat.pdf',
          );
        },
      ),
    );
  }
}
