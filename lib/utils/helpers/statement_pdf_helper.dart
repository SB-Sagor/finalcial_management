import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:bangla_pdf/bangla_pdf.dart' hide Text;
import 'safe_bangla_shaper.dart';
import 'statement_html_helper.dart';
import '../../data/models/person_model.dart';
import '../../data/services/storage_service.dart';

class StatementPdfHelper {
  StatementPdfHelper._();

  /// Generates a bank-grade Customer Account Statement PDF in Bengali or English
  /// with 100% smooth Kalpurush/Noto Sans Bengali typography via WebView engine.
  static Future<Uint8List> generateStatementPdf({
    required PersonModel person,
    required List<Map<String, dynamic>> entries,
    required double totalBilled,
    required double totalPaid,
    required double netDue,
    String language = 'bn',
  }) async {
    final business = StorageService.instance.getBusinessProfile();
    final isEnglish = language == 'en';

    // Sort entries chronologically for bank-grade statement ledger calculation
    final sortedEntries = List<Map<String, dynamic>>.from(entries);
    sortedEntries.sort((a, b) {
      final aDate = a['date'] as DateTime? ?? DateTime.now();
      final bDate = b['date'] as DateTime? ?? DateTime.now();
      return aDate.compareTo(bDate);
    });

    // 1. Try Native OS Chromium/WebKit Printing Engine (100% flawless HarfBuzz Bengali rendering)
    try {
      final info = await Printing.info();
      if (info.canConvertHtml) {
        final html = StatementHtmlHelper.buildStatementHtml(
          person: person,
          entries: sortedEntries,
          totalBilled: totalBilled,
          totalPaid: totalPaid,
          netDue: netDue,
          isEnglish: isEnglish,
        );
        // ignore: deprecated_member_use
        final bytes = await Printing.convertHtml(
          html: html,
          format: PdfPageFormat.a4,
        );
        if (bytes.isNotEmpty) {
          return bytes;
        }
      }
    } catch (e) {
      debugPrint('Statement Printing.convertHtml fallback: $e');
    }

    // 2. Pure Dart PDF Generation fallback
    final pdf = pw.Document();

    String fixTxt(String text) {
      if (isEnglish) return text;
      return SafeBanglaShaper.safeEncodeAnsi(text);
    }

    pw.Font? regularFont;
    pw.Font? boldFont;

    if (!isEnglish) {
      try {
        regularFont = BanglaFontManager().defaultFont;
        boldFont = regularFont;
      } catch (_) {
        try {
          regularFont = await PdfGoogleFonts.notoSansBengaliRegular();
          boldFont = await PdfGoogleFonts.notoSansBengaliBold();
        } catch (_) {}
      }
    }

    final theme = regularFont != null
        ? pw.ThemeData.withFont(base: regularFont, bold: boldFont)
        : pw.ThemeData.base();

    final now = DateTime.now();
    final generatedDateStr =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final statementId =
        'STMT-${now.year}${now.month.toString().padLeft(2, '0')}-${person.id.replaceAll(RegExp(r'[^0-9]'), '').padLeft(4, '0')}';

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(26),
        theme: theme,
        header: (pw.Context context) {
          return pw.Column(
            children: [
              // --- Bank / Enterprise Header ---
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        fixTxt(business.businessName),
                        style: pw.TextStyle(
                          fontSize: 19,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        fixTxt(business.tagline),
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        fixTxt(
                          isEnglish
                              ? 'Address: ${business.address} | Phone: ${business.phone}'
                              : 'ঠিকানা: ${business.address} | মোবাইল: ${business.phone}',
                        ),
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: PdfColors.grey800,
                        ),
                      ),
                      pw.Text(
                        fixTxt(
                          isEnglish
                              ? 'Proprietor: ${business.proprietorName}'
                              : 'প্রোপাইটর: ${business.proprietorName}',
                        ),
                        style: const pw.TextStyle(
                          fontSize: 8.5,
                          color: PdfColors.grey800,
                        ),
                      ),
                    ],
                  ),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.green50,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(5),
                      ),
                      border: pw.Border.all(
                        color: PdfColors.green800,
                        width: 0.8,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          fixTxt(
                            isEnglish
                                ? 'CUSTOMER ACCOUNT STATEMENT'
                                : 'গ্রাহক লেজার হিসাব বিবরণী',
                          ),
                          style: pw.TextStyle(
                            fontSize: 10,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green900,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'ID: $statementId',
                          style: const pw.TextStyle(
                            fontSize: 7.5,
                            color: PdfColors.grey700,
                          ),
                        ),
                        pw.Text(
                          fixTxt(
                            isEnglish
                                ? 'Date: $generatedDateStr'
                                : 'তারিখ: $generatedDateStr',
                          ),
                          style: const pw.TextStyle(
                            fontSize: 7.5,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 7),
              pw.Container(height: 1.5, color: PdfColors.green900),
              pw.SizedBox(height: 10),
            ],
          );
        },
        build: (pw.Context context) {
          // Calculate running balance per row
          double runningBal = 0.0;
          final List<List<String>> tableData = [];

          for (var item in sortedEntries) {
            final date = item['date'] as DateTime? ?? DateTime.now();
            final dateStr =
                '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
            final desc = fixTxt(item['title']?.toString() ?? '');
            final ref = item['ref']?.toString() ?? '-';
            final double dr = (item['debit'] as num?)?.toDouble() ?? 0.0;
            final double cr = (item['credit'] as num?)?.toDouble() ?? 0.0;

            runningBal += (dr - cr);

            tableData.add([
              dateStr,
              desc,
              ref,
              dr > 0 ? '৳${dr.toStringAsFixed(0)}' : '-',
              cr > 0 ? '৳${cr.toStringAsFixed(0)}' : '-',
              '৳${runningBal.toStringAsFixed(0)}',
            ]);
          }

          if (tableData.isEmpty) {
            tableData.add([
              generatedDateStr,
              fixTxt(
                isEnglish
                    ? 'No transactions or bills recorded'
                    : 'কোনো চালান বা লেনদেন রেকর্ড নেই',
              ),
              '-',
              '-',
              '-',
              '৳0',
            ]);
          }

          return [
            // --- Customer Details Card ---
            pw.Container(
              padding: const pw.EdgeInsets.all(9),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        fixTxt(
                          isEnglish ? 'Account Holder:' : 'গ্রাহক / হিসাবধারী:',
                        ),
                        style: const pw.TextStyle(
                          fontSize: 8,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        fixTxt(person.name),
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                      if (person.phone.isNotEmpty) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(
                          fixTxt(
                            isEnglish
                                ? 'Phone: ${person.phone}'
                                : 'মোবাইল: ${person.phone}',
                          ),
                          style: const pw.TextStyle(
                            fontSize: 8.5,
                            color: PdfColors.grey800,
                          ),
                        ),
                      ],
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        fixTxt(
                          isEnglish
                              ? 'Project / Location:'
                              : 'সাইট / প্রজেক্ট:',
                        ),
                        style: const pw.TextStyle(
                          fontSize: 8,
                          color: PdfColors.grey700,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        fixTxt(
                          person.displaySubtitle.isNotEmpty
                              ? person.displaySubtitle
                              : (isEnglish
                                    ? 'General Customer'
                                    : 'সাধারণ কাস্টমার'),
                        ),
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.grey900,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        fixTxt(
                          isEnglish
                              ? 'Account Type: Commercial Ledger'
                              : 'হিসাবের ধরন: বাণিজ্যিক লেজার',
                        ),
                        style: const pw.TextStyle(
                          fontSize: 7.5,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),

            // --- 3 Summary Stat Boxes (Bank Statement Style) ---
            pw.Row(
              children: [
                // Box 1: Total Debits
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      vertical: 7,
                      horizontal: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.blue50,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(5),
                      ),
                      border: pw.Border.all(
                        color: PdfColors.blue300,
                        width: 0.6,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          fixTxt(
                            isEnglish
                                ? 'Total Invoiced (Debit)'
                                : 'মোট চালানের মূল্য (ডেবিট)',
                          ),
                          style: const pw.TextStyle(
                            fontSize: 7.5,
                            color: PdfColors.blue900,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          '৳${totalBilled.toStringAsFixed(0)}',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 7),

                // Box 2: Total Credits
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      vertical: 7,
                      horizontal: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.green50,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(5),
                      ),
                      border: pw.Border.all(
                        color: PdfColors.green300,
                        width: 0.6,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          fixTxt(
                            isEnglish
                                ? 'Total Paid (Credit)'
                                : 'মোট পরিশোধ / জমা (ক্রেডিট)',
                          ),
                          style: const pw.TextStyle(
                            fontSize: 7.5,
                            color: PdfColors.green900,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          '৳${totalPaid.toStringAsFixed(0)}',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                pw.SizedBox(width: 7),

                // Box 3: Net Outstanding Balance
                pw.Expanded(
                  child: pw.Container(
                    padding: const pw.EdgeInsets.symmetric(
                      vertical: 7,
                      horizontal: 8,
                    ),
                    decoration: pw.BoxDecoration(
                      color: netDue > 0 ? PdfColors.red50 : PdfColors.green50,
                      borderRadius: const pw.BorderRadius.all(
                        pw.Radius.circular(5),
                      ),
                      border: pw.Border.all(
                        color: netDue > 0
                            ? PdfColors.red300
                            : PdfColors.green300,
                        width: 0.6,
                      ),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          fixTxt(
                            isEnglish
                                ? 'Net Due Balance'
                                : 'বর্তমান সমাপনী বকেয়া',
                          ),
                          style: pw.TextStyle(
                            fontSize: 7.5,
                            color: netDue > 0
                                ? PdfColors.red900
                                : PdfColors.green900,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 3),
                        pw.Text(
                          netDue > 0
                              ? '৳${netDue.toStringAsFixed(0)}'
                              : fixTxt(isEnglish ? 'CLEARED' : 'পরিশোধিত'),
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: netDue > 0
                                ? PdfColors.red900
                                : PdfColors.green900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 12),

            // --- Statement Ledger Table ---
            pw.TableHelper.fromTextArray(
              headers: isEnglish
                  ? [
                      'Date',
                      'Description',
                      'Ref No.',
                      'Debit (৳)',
                      'Credit (৳)',
                      'Balance (৳)',
                    ]
                  : [
                      fixTxt('তারিখ'),
                      fixTxt('বিবরণ'),
                      fixTxt('চালান/ভাউচার'),
                      fixTxt('ডেবিট (বিল ৳)'),
                      fixTxt('ক্রেডিট (জমা ৳)'),
                      fixTxt('জের (বকেয়া ৳)'),
                    ],
              data: tableData,
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColors.green900,
              ),
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.4),
                ),
              ),
              cellStyle: const pw.TextStyle(
                fontSize: 8,
                color: PdfColors.black,
              ),
              cellAlignment: pw.Alignment.centerLeft,
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.center,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
                5: pw.Alignment.centerRight,
              },
              headerAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerLeft,
                2: pw.Alignment.center,
                3: pw.Alignment.centerRight,
                4: pw.Alignment.centerRight,
                5: pw.Alignment.centerRight,
              },
              cellPadding: const pw.EdgeInsets.symmetric(
                vertical: 5,
                horizontal: 5,
              ),
            ),
            pw.SizedBox(height: 8),

            // --- Grand Total Summary Row ---
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                vertical: 5,
                horizontal: 7,
              ),
              decoration: const pw.BoxDecoration(
                color: PdfColors.grey200,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    fixTxt(
                      isEnglish
                          ? 'GRAND TOTALS / CLOSING BALANCE:'
                          : 'সর্বমোট হিসাব ও সমাপনী জের:',
                    ),
                    style: pw.TextStyle(
                      fontSize: 8.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.black,
                    ),
                  ),
                  pw.Row(
                    children: [
                      pw.Text(
                        'DR: ৳${totalBilled.toStringAsFixed(0)}',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue900,
                        ),
                      ),
                      pw.SizedBox(width: 10),
                      pw.Text(
                        'CR: ৳${totalPaid.toStringAsFixed(0)}',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.green900,
                        ),
                      ),
                      pw.SizedBox(width: 10),
                      pw.Text(
                        'BAL: ৳${netDue.toStringAsFixed(0)}',
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.red900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 18),

            // --- Bank-Style Terms & Signatures ---
            pw.Text(
              fixTxt(
                isEnglish
                    ? 'Note: Please notify us of any discrepancy within 7 business days of statement date.'
                    : 'বিশেষ দ্রষ্টব্য: হিসাব সংক্রান্ত কোনো আপত্তি থাকলে অনুগ্রহ করে ৭ কার্যদিবসের মধ্যে অবহিত করবেন।',
              ),
              style: const pw.TextStyle(
                fontSize: 7.5,
                color: PdfColors.grey700,
              ),
            ),
            pw.SizedBox(height: 28),

            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  children: [
                    pw.Container(
                      width: 120,
                      height: 0.8,
                      color: PdfColors.grey600,
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      fixTxt(
                        isEnglish
                            ? "Customer's Signature"
                            : "গ্রাহকের স্বাক্ষর",
                      ),
                      style: const pw.TextStyle(
                        fontSize: 8,
                        color: PdfColors.grey800,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Container(
                      width: 130,
                      height: 0.8,
                      color: PdfColors.grey600,
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      fixTxt(
                        isEnglish
                            ? "Authorized Signatory & Seal"
                            : "কর্তৃপক্ষের স্বাক্ষর ও সীল",
                      ),
                      style: const pw.TextStyle(
                        fontSize: 8,
                        color: PdfColors.grey800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Center(
              child: pw.Text(
                'This is an official computer-generated account statement issued by BusinessBro ERP.',
                style: const pw.TextStyle(
                  fontSize: 6.5,
                  color: PdfColors.grey500,
                ),
              ),
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }
}
