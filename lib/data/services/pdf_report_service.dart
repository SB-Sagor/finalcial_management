import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:finalcial_management/data/models/business_profile_model.dart';
import 'package:finalcial_management/data/models/person_model.dart';
import 'package:finalcial_management/data/models/transaction_model.dart';
import 'package:finalcial_management/data/repositories/ledger_repository.dart';
import 'package:finalcial_management/data/repositories/people_repository.dart';
import 'package:finalcial_management/data/repositories/trip_expense_repository.dart';
import 'package:finalcial_management/data/services/storage_service.dart';

class PdfReportService {
  final LedgerRepository _ledgerRepo = LedgerRepositoryImpl();
  final PeopleRepository _peopleRepo = PeopleRepositoryImpl();
  final TripExpenseRepository _tripExpenseRepo = TripExpenseRepositoryImpl();

  static PdfReportService? _instance;
  static PdfReportService get instance => _instance ??= PdfReportService();

  Future<pw.ThemeData> _getBengaliTheme() async {
    pw.Font? regular;
    pw.Font? bold;
    try {
      regular = await PdfGoogleFonts.notoSansBengaliRegular();
      bold = await PdfGoogleFonts.notoSansBengaliBold();
    } catch (_) {
      // Offline fallback: Use default standard font if network unavailable
    }
    return regular != null
        ? pw.ThemeData.withFont(base: regular, bold: bold)
        : pw.ThemeData.base();
  }

  pw.Widget _buildHeader(BusinessProfileModel business, String reportTitle) {
    final now = DateTime.now();
    final dateStr = '${now.day}/${now.month}/${now.year}';

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Center(
          child: pw.Column(
            children: [
              pw.Text(
                business.businessName,
                style: pw.TextStyle(
                  fontSize: 20,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.green900,
                ),
              ),
              if (business.tagline.isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 2),
                  child: pw.Text(
                    business.tagline,
                    style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                  ),
                ),
              pw.SizedBox(height: 3),
              pw.Text(
                'প্রোপাইটর: ${business.proprietorName} | মোবাইল: ${business.phone}',
                style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
              ),
              if (business.address.isNotEmpty)
                pw.Text(
                  'ঠিকানা: ${business.address}',
                  style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey800),
                ),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Container(height: 1.5, color: PdfColors.green800),
        pw.SizedBox(height: 6),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              reportTitle,
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900),
            ),
            pw.Text(
              'জেনারেট তারিখ: $dateStr',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
          ],
        ),
        pw.SizedBox(height: 10),
      ],
    );
  }

  pw.Widget _buildFooter() {
    return pw.Column(
      children: [
        pw.SizedBox(height: 24),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Container(width: 130, height: 0.8, color: PdfColors.grey600),
                pw.SizedBox(height: 4),
                pw.Text('হিসাব রক্ষকের স্বাক্ষর', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Container(width: 130, height: 0.8, color: PdfColors.grey600),
                pw.SizedBox(height: 4),
                pw.Text('প্রোপাইটরের স্বাক্ষর', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Center(
          child: pw.Text(
            'Powered by BusinessBro • ডিজিটাল ব্যবসায়িক হিসাব সমাধান',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
          ),
        ),
      ],
    );
  }

  /// 1. Generate Complete Ledger Statement PDF
  Future<Uint8List> generateFullLedgerPdf() async {
    final pdf = pw.Document();
    final theme = await _getBengaliTheme();
    final business = StorageService.instance.getBusinessProfile();
    final transactions = _ledgerRepo.getAllTransactions();

    double totalIn = 0.0;
    double totalOut = 0.0;
    for (var tx in transactions) {
      if (tx.type == TransactionType.cashIn) {
        totalIn += tx.amount;
      } else {
        totalOut += tx.amount;
      }
    }
    final netBalance = totalIn - totalOut;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return [
            _buildHeader(business, 'সার্বিক লেজার ও ট্রানজাকশন খাতা'),

            // Summary KPI Cards
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: PdfColors.grey100,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColors.grey300),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  pw.Column(
                    children: [
                      pw.Text('মোট জমা (Cash In)', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                      pw.SizedBox(height: 2),
                      pw.Text('৳ ${totalIn.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.green800)),
                    ],
                  ),
                  pw.Container(width: 1, height: 24, color: PdfColors.grey400),
                  pw.Column(
                    children: [
                      pw.Text('মোট খরচ (Cash Out)', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                      pw.SizedBox(height: 2),
                      pw.Text('৳ ${totalOut.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.red800)),
                    ],
                  ),
                  pw.Container(width: 1, height: 24, color: PdfColors.grey400),
                  pw.Column(
                    children: [
                      pw.Text('নগদ উদ্বৃত্ত (Net Balance)', style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        '৳ ${netBalance.toStringAsFixed(0)}',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: netBalance >= 0 ? PdfColors.green900 : PdfColors.red900,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),

            // Transactions Table
            if (transactions.isEmpty)
              pw.Center(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(20),
                  child: pw.Text('কোনো লেনদেন রেকর্ড পাওয়া যায়নি।', style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey600)),
                ),
              )
            else
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                columnWidths: {
                  0: const pw.FixedColumnWidth(25),
                  1: const pw.FixedColumnWidth(55),
                  2: const pw.FlexColumnWidth(3),
                  3: const pw.FlexColumnWidth(2),
                  4: const pw.FixedColumnWidth(50),
                  5: const pw.FixedColumnWidth(65),
                  6: const pw.FixedColumnWidth(65),
                },
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('#', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('তারিখ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('বিবরণ / শিরোনাম', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('খাত (Category)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('মাধ্যম', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('জমা (৳)', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.green900))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('খরচ (৳)', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.red900))),
                    ],
                  ),

                  // Data Rows
                  ...transactions.asMap().entries.map((entry) {
                    final index = entry.key + 1;
                    final tx = entry.value;
                    final isEven = entry.key % 2 == 0;
                    final txDate = '${tx.date.day}/${tx.date.month}/${tx.date.year}';

                    return pw.TableRow(
                      decoration: pw.BoxDecoration(color: isEven ? PdfColors.white : PdfColors.grey50),
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('$index', style: const pw.TextStyle(fontSize: 8))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(txDate, style: const pw.TextStyle(fontSize: 8))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(tx.title, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(tx.category, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(tx.paymentMethod, style: const pw.TextStyle(fontSize: 8))),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(
                            tx.type == TransactionType.cashIn ? tx.amount.toStringAsFixed(0) : '-',
                            textAlign: pw.TextAlign.right,
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                          ),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(
                            tx.type == TransactionType.cashOut ? tx.amount.toStringAsFixed(0) : '-',
                            textAlign: pw.TextAlign.right,
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.red900),
                          ),
                        ),
                      ],
                    );
                  }),

                  // Table Total Footer
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('সর্বমোট (Total)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('৳ ${totalIn.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.green900)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('৳ ${totalOut.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.red900)),
                      ),
                    ],
                  ),
                ],
              ),

            _buildFooter(),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// 2. Generate Monthly Profit & Loss Statement PDF
  Future<Uint8List> generateProfitLossPdf() async {
    final pdf = pw.Document();
    final theme = await _getBengaliTheme();
    final business = StorageService.instance.getBusinessProfile();
    final transactions = _ledgerRepo.getAllTransactions();
    final tripExpenses = _tripExpenseRepo.getAllTripExpenses();

    // Grouping calculations
    double totalRevenue = 0.0;
    double totalTripExpense = 0.0;
    double fuelExpense = 0.0;
    double tollExpense = 0.0;
    double otherTripExpense = 0.0;
    double otherGeneralExpense = 0.0;

    for (var tx in transactions) {
      if (tx.type == TransactionType.cashIn) {
        totalRevenue += tx.amount;
      } else {
        // If not a trip expense, track as other general expense
        otherGeneralExpense += tx.amount;
      }
    }

    for (var exp in tripExpenses) {
      fuelExpense += exp.fuelExpense;
      tollExpense += exp.tollExpense;
      otherTripExpense += exp.otherExpense;
      totalTripExpense += exp.totalExpense;
    }

    final totalExpense = totalTripExpense + otherGeneralExpense;
    final netProfit = totalRevenue - totalExpense;
    final isProfitable = netProfit >= 0;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return [
            _buildHeader(business, 'মাসিক লাভ-ক্ষতি ও পরিচালন ব্যয় স্টেটমেন্ট'),

            // Profit / Loss Highlight Badge
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 10, horizontal: 14),
              decoration: pw.BoxDecoration(
                color: isProfitable ? PdfColors.green50 : PdfColors.red50,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: isProfitable ? PdfColors.green700 : PdfColors.red700, width: 1.2),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        isProfitable ? 'ব্যবসায়িক ফলাফল: নিট লাভ (PROFIT)' : 'ব্যবসায়িক ফলাফল: নিট লোকসান (LOSS)',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: isProfitable ? PdfColors.green900 : PdfColors.red900,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text('মোট আয় থেকে সমস্ত গাড়ি খরচ ও পরিচালন ব্যয় বাদের হিসাব', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                    ],
                  ),
                  pw.Text(
                    '৳ ${netProfit.abs().toStringAsFixed(0)}',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: isProfitable ? PdfColors.green900 : PdfColors.red900,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 16),

            // Revenue Section
            pw.Text('১. আয় ও বিক্রয় কালেকশন (Total Revenue)', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
              columnWidths: {
                0: const pw.FlexColumnWidth(4),
                1: const pw.FixedColumnWidth(100),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('খাত / উৎস', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('টাকা (৳)', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('মাল বিক্রয় ও কাস্টমার কালেকশন (Cash In)', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৳ ${totalRevenue.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.green900))),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 16),

            // Expenses Breakdown Section
            pw.Text('২. ব্যয় ও পরিচালন খরচ বিশ্লেষণ (Operating Expenses)', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
            pw.SizedBox(height: 6),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
              columnWidths: {
                0: const pw.FixedColumnWidth(25),
                1: const pw.FlexColumnWidth(4),
                2: const pw.FixedColumnWidth(100),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('#', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('খরচের খাত', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('টাকা (৳)', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('১', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('তেল ও অকটেন / জ্বালানি খরচ', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৳ ${fuelExpense.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 8))),
                  ],
                ),
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey50),
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('২', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('রোড টোল ও ঘাট খরচ', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৳ ${tollExpense.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 8))),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৩', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('অন্যান্য ট্রিপ ও গাড়ি খরচ', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৳ ${otherTripExpense.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 8))),
                  ],
                ),
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey50),
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৪', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('সাধারণ ও অন্যান্য দোকান ব্যয়', style: const pw.TextStyle(fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৳ ${otherGeneralExpense.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: const pw.TextStyle(fontSize: 8))),
                  ],
                ),
                // Total Expense Row
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                  children: [
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('সর্বমোট খরচ (Total Expenses)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                    pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('৳ ${totalExpense.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.red900))),
                  ],
                ),
              ],
            ),

            _buildFooter(),
          ];
        },
      ),
    );

    return pdf.save();
  }

  /// 3. Generate Outstanding Receivables / Due List PDF
  Future<Uint8List> generateDueListPdf() async {
    final pdf = pw.Document();
    final theme = await _getBengaliTheme();
    final business = StorageService.instance.getBusinessProfile();
    final allPeople = _peopleRepo.getAllPeople();

    // Filter clients with pending dues and sort by due descending
    final debtors = allPeople
        .where((p) => p.type == PersonType.client && p.dueOrAdvanceAmount > 0)
        .toList()
      ..sort((a, b) => b.dueOrAdvanceAmount.compareTo(a.dueOrAdvanceAmount));

    final double grandDue = debtors.fold(0.0, (acc, item) => acc + item.dueOrAdvanceAmount);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return [
            _buildHeader(business, 'বকেয়া খাতার পূর্ণাঙ্গ রিপোর্ট ও দেনাদার তালিকা'),

            // Summary Info Box
            pw.Container(
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.amber50,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                border: pw.Border.all(color: PdfColors.amber800, width: 1),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('মোট দেনাদার কাস্টমার সংখ্যা: ${debtors.length} জন', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900)),
                      pw.SizedBox(height: 2),
                      pw.Text('বাজারে অনাদায়ী বকেয়া দ্রুত আদায়ের জন্য নোটিশ প্রদান করুন', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('সর্বমোট বকেয়া পাওনা', style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
                      pw.SizedBox(height: 2),
                      pw.Text('৳ ${grandDue.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.red900)),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 14),

            if (debtors.isEmpty)
              pw.Center(
                child: pw.Padding(
                  padding: const pw.EdgeInsets.all(30),
                  child: pw.Text('মাশাআল্লাহ! বাজারে কোনো অনাদায়ী বকেয়া নেই।', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold, color: PdfColors.green900)),
                ),
              )
            else
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.6),
                columnWidths: {
                  0: const pw.FixedColumnWidth(25),
                  1: const pw.FlexColumnWidth(3),
                  2: const pw.FlexColumnWidth(2.2),
                  3: const pw.FlexColumnWidth(3),
                  4: const pw.FixedColumnWidth(85),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('#', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('কাস্টমারের নাম', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('মোবাইল নাম্বার', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('প্রজেক্ট / ঠিকানা', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('বকেয়া টাকা (৳)', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.red900))),
                    ],
                  ),
                  ...debtors.asMap().entries.map((entry) {
                    final index = entry.key + 1;
                    final client = entry.value;
                    final isEven = entry.key % 2 == 0;

                    return pw.TableRow(
                      decoration: pw.BoxDecoration(color: isEven ? PdfColors.white : PdfColors.grey50),
                      children: [
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('$index', style: const pw.TextStyle(fontSize: 8))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(client.name, style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(client.phone.isEmpty ? '-' : client.phone, style: const pw.TextStyle(fontSize: 8))),
                        pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text(client.projectOrRole.isEmpty ? '-' : client.projectOrRole, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700))),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(5),
                          child: pw.Text(
                            '৳ ${client.dueOrAdvanceAmount.toStringAsFixed(0)}',
                            textAlign: pw.TextAlign.right,
                            style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.red900),
                          ),
                        ),
                      ],
                    );
                  }),
                  // Grand total row
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('সর্বমোট বকেয়া পাওনা', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8))),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                      pw.Padding(padding: const pw.EdgeInsets.all(5), child: pw.Text('')),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(5),
                        child: pw.Text('৳ ${grandDue.toStringAsFixed(0)}', textAlign: pw.TextAlign.right, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 8, color: PdfColors.red900)),
                      ),
                    ],
                  ),
                ],
              ),

            pw.SizedBox(height: 12),
            pw.Text(
              'জরুরি নোটিশ: উপরে উল্লেখিত সকল বকেয়া হিসাব ব্যবসায়িক লেনদেন রেকর্ডের অংশ। কোনো অমিল পরিলক্ষিত হলে অতিসত্বর যোগাযোগ করার অনুরোধ জানানো হচ্ছে।',
              style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
            ),

            _buildFooter(),
          ];
        },
      ),
    );

    return pdf.save();
  }
}

