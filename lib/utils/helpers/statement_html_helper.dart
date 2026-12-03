import '../../data/models/person_model.dart';
import '../../data/services/storage_service.dart';
import 'number_to_words_helper.dart';

class StatementHtmlHelper {
  StatementHtmlHelper._();

  /// Builds a bank-grade, HarfBuzz-compliant HTML5 Account Statement document
  /// with 100% flawless Bengali typography, running balance ledger, and summary breakdown.
  static String buildStatementHtml({
    required PersonModel person,
    required List<Map<String, dynamic>> entries,
    required double totalBilled,
    required double totalPaid,
    required double netDue,
    bool isEnglish = false,
  }) {
    final business = StorageService.instance.getBusinessProfile();

    final now = DateTime.now();
    final dayStr = now.day.toString().padLeft(2, '0');
    final monthStr = now.month.toString().padLeft(2, '0');
    final yearStr = now.year.toString();
    final generatedDateStr = '$dayStr/$monthStr/$yearStr';
    final statementId =
        'STMT-$yearStr$monthStr-${person.id.replaceAll(RegExp(r'[^0-9]'), '').padLeft(4, '0')}';

    final isSettled = netDue <= 0;
    final inWords = isEnglish
        ? NumberToWordsHelper.toEnglishWords(netDue > 0 ? netDue : totalPaid)
        : NumberToWordsHelper.toBanglaWords(netDue > 0 ? netDue : totalPaid);

    // Sort entries chronologically for bank-grade statement ledger calculation
    final sortedEntries = List<Map<String, dynamic>>.from(entries);
    sortedEntries.sort((a, b) {
      final aDate = a['date'] as DateTime? ?? DateTime.now();
      final bDate = b['date'] as DateTime? ?? DateTime.now();
      return aDate.compareTo(bDate);
    });

    // Build ledger rows with running balance
    double runningBal = 0.0;
    final StringBuffer tableRows = StringBuffer();

    for (var item in sortedEntries) {
      final date = item['date'] as DateTime? ?? DateTime.now();
      final dateStr =
          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
      final desc = item['title']?.toString() ?? '';
      final ref = item['ref']?.toString() ?? '-';
      final double dr = (item['debit'] as num?)?.toDouble() ?? 0.0;
      final double cr = (item['credit'] as num?)?.toDouble() ?? 0.0;

      runningBal += (dr - cr);

      tableRows.write('''
      <tr>
        <td style="text-align: center; white-space: nowrap;">$dateStr</td>
        <td><strong>$desc</strong></td>
        <td style="text-align: center; font-family: monospace; font-size: 10px;">$ref</td>
        <td style="text-align: right; color: #1a1a1a;">${dr > 0 ? '৳${dr.toStringAsFixed(0)}' : '-'}</td>
        <td style="text-align: right; color: #1b5e20; font-weight: 600;">${cr > 0 ? '৳${cr.toStringAsFixed(0)}' : '-'}</td>
        <td style="text-align: right; font-weight: 700; color: ${runningBal > 0 ? '#c62828' : '#1b5e20'};">৳${runningBal.toStringAsFixed(0)}</td>
      </tr>
      ''');
    }

    if (sortedEntries.isEmpty) {
      tableRows.write('''
      <tr>
        <td colspan="6" style="text-align: center; padding: 20px; color: #888;">
          ${isEnglish ? 'No transactions or bills recorded' : 'কোনো চালান বা লেনদেন রেকর্ড নেই'}
        </td>
      </tr>
      ''');
    }

    return '''
<!DOCTYPE html>
<html lang="${isEnglish ? 'en' : 'bn'}">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Account Statement - ${person.name}</title>
<style>
  @import url('https://fonts.googleapis.com/css2?family=Noto+Sans+Bengali:wght@400;500;600;700&family=Inter:wght@400;600;700&display=swap');

  @page {
    size: A4 portrait;
    margin: 12mm 14mm 12mm 14mm;
  }

  * {
    box-sizing: border-box;
    margin: 0;
    padding: 0;
  }

  body {
    font-family: 'Noto Sans Bengali', 'SolaimanLipi', 'Kalpurush', 'Inter', -apple-system, sans-serif;
    color: #1a1a1a;
    background: #ffffff;
    font-size: 11px;
    line-height: 1.4;
    -webkit-print-color-adjust: exact;
    print-color-adjust: exact;
  }

  .container {
    width: 100%;
    max-width: 800px;
    margin: 0 auto;
  }

  /* Header */
  .header-table {
    width: 100%;
    border-bottom: 2px solid #1b5e20;
    padding-bottom: 8px;
    margin-bottom: 12px;
  }

  .company-title {
    font-size: 21px;
    font-weight: 700;
    color: #1b5e20;
    letter-spacing: 0.2px;
  }

  .company-sub {
    font-size: 10.5px;
    color: #444;
    margin-top: 2px;
  }

  .statement-badge-box {
    text-align: right;
  }

  .badge-title {
    display: inline-block;
    background: #e8f5e9;
    color: #1b5e20;
    border: 1px solid #1b5e20;
    padding: 4px 10px;
    font-size: 11px;
    font-weight: 700;
    border-radius: 4px;
    letter-spacing: 0.3px;
  }

  .meta-text {
    font-size: 9.5px;
    color: #555;
    margin-top: 4px;
  }

  /* Customer Info Card */
  .info-card {
    width: 100%;
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 6px;
    padding: 10px 14px;
    margin-bottom: 14px;
  }

  .info-grid {
    display: table;
    width: 100%;
  }

  .info-col {
    display: table-cell;
    vertical-align: top;
  }

  .info-label {
    font-size: 9.5px;
    color: #64748b;
    text-transform: uppercase;
    font-weight: 600;
  }

  .info-value {
    font-size: 13px;
    font-weight: 700;
    color: #0f172a;
    margin-top: 2px;
  }

  /* 3 Summary Cards */
  .summary-cards-table {
    width: 100%;
    border-collapse: separate;
    border-spacing: 8px 0;
    margin-bottom: 14px;
  }

  .summary-card {
    background: #ffffff;
    border: 1px solid #cbd5e1;
    border-radius: 6px;
    padding: 10px;
    text-align: center;
  }

  .card-billed {
    border-left: 4px solid #3b82f6;
  }

  .card-paid {
    border-left: 4px solid #16a34a;
  }

  .card-due {
    border-left: 4px solid ${isSettled ? '#16a34a' : '#dc2626'};
  }

  .summary-label {
    font-size: 9.5px;
    color: #64748b;
    font-weight: 600;
  }

  .summary-amount {
    font-size: 16px;
    font-weight: 700;
    margin-top: 3px;
  }

  /* Ledger Statement Table */
  .ledger-table {
    width: 100%;
    border-collapse: collapse;
    margin-bottom: 12px;
  }

  .ledger-table th {
    background: #1b5e20;
    color: #ffffff;
    font-weight: 700;
    font-size: 10.5px;
    padding: 7px 8px;
    border: 1px solid #1b5e20;
  }

  .ledger-table td {
    padding: 7px 8px;
    border: 1px solid #cbd5e1;
    font-size: 10.5px;
  }

  .ledger-table tr:nth-child(even) td {
    background: #f8fafc;
  }

  .total-row td {
    background: #f1f5f9 !important;
    font-weight: 700;
    font-size: 11px;
    border-top: 2px solid #1b5e20 !important;
  }

  /* In Words */
  .words-box {
    background: #f8fafc;
    border: 1px dashed #94a3b8;
    padding: 8px 12px;
    border-radius: 5px;
    font-size: 10px;
    color: #334155;
    margin-bottom: 24px;
  }

  /* Signatures */
  .sign-table {
    width: 100%;
    margin-top: 35px;
  }

  .sign-line {
    width: 150px;
    border-top: 1px solid #475569;
    margin-bottom: 4px;
  }

  .sign-text {
    font-size: 10px;
    color: #475569;
  }

  /* Footer Notice */
  .footer-notice {
    text-align: center;
    font-size: 8.5px;
    color: #94a3b8;
    margin-top: 25px;
    border-top: 1px solid #e2e8f0;
    padding-top: 6px;
  }
</style>
</head>
<body>
<div class="container">

  <!-- Header -->
  <table class="header-table">
    <tr>
      <td style="width: 60%; vertical-align: top;">
        <div class="company-title">${business.businessName}</div>
        <div class="company-sub">${business.tagline}</div>
        <div class="company-sub">
          ${isEnglish ? 'Address' : 'ঠিকানা'}: ${business.address} | 
          ${isEnglish ? 'Phone' : 'মোবাইল'}: ${business.phone}
        </div>
        <div class="company-sub">
          ${isEnglish ? 'Proprietor' : 'প্রোপাইটর'}: ${business.proprietorName}
        </div>
      </td>
      <td style="width: 40%; vertical-align: top;" class="statement-badge-box">
        <div class="badge-title">
          ${isEnglish ? 'CUSTOMER ACCOUNT STATEMENT' : 'গ্রাহক লেজার হিসাব বিবরণী'}
        </div>
        <div class="meta-text"><strong>ID:</strong> $statementId</div>
        <div class="meta-text">${isEnglish ? 'Date' : 'তারিখ'}: $generatedDateStr</div>
        <div class="meta-text">${isEnglish ? 'Status' : 'অবস্থা'}: <span style="color: ${isSettled ? '#16a34a' : '#dc2626'}; font-weight: bold;">${isSettled ? (isEnglish ? 'SETTLED' : 'পরিশোধিত') : (isEnglish ? 'DUE / PENDING' : 'চলতি বকেয়া')}</span></div>
      </td>
    </tr>
  </table>

  <!-- Customer Details Card -->
  <div class="info-card">
    <div class="info-grid">
      <div class="info-col" style="width: 50%;">
        <div class="info-label">${isEnglish ? 'Account Holder / Client' : 'গ্রাহক / হিসাবধারী'}:</div>
        <div class="info-value">${person.name}</div>
        ${person.phone.isNotEmpty ? '<div style="font-size: 10.5px; color: #475569; margin-top: 2px;">📞 ${person.phone}</div>' : ''}
      </div>
      <div class="info-col" style="width: 50%; text-align: right;">
        <div class="info-label">${isEnglish ? 'Site / Project Location' : 'সাইট / প্রজেক্টের ঠিকানা'}:</div>
        <div class="info-value" style="font-size: 12px;">${person.projectOrRole.isNotEmpty ? person.projectOrRole : (isEnglish ? 'General Customer' : 'সাধারণ কাস্টমার')}</div>
        <div style="font-size: 10px; color: #64748b; margin-top: 2px;">${isEnglish ? 'Ledger Type: Customer Account' : 'হিসাবের ধরণ: গ্রাহক খাতা'}</div>
      </div>
    </div>
  </div>

  <!-- 3 Summary Breakdown Cards -->
  <table class="summary-cards-table">
    <tr>
      <td class="summary-card card-billed" style="width: 33.33%;">
        <div class="summary-label">${isEnglish ? 'TOTAL BILLED (DEBIT)' : 'মোট চালানের মূল্য (ডেবিট)'}</div>
        <div class="summary-amount" style="color: #1e3a8a;">৳${totalBilled.toStringAsFixed(0)}</div>
      </td>
      <td class="summary-card card-paid" style="width: 33.33%;">
        <div class="summary-label">${isEnglish ? 'TOTAL PAID / RECEIVED (CREDIT)' : 'মোট পরিশোধ / জমা (ক্রেডিট)'}</div>
        <div class="summary-amount" style="color: #16a34a;">৳${totalPaid.toStringAsFixed(0)}</div>
      </td>
      <td class="summary-card card-due" style="width: 33.33%;">
        <div class="summary-label">${isEnglish ? 'CURRENT BALANCE / NET DUE' : 'বর্তমান সমাপনী বকেয়া'}</div>
        <div class="summary-amount" style="color: ${isSettled ? '#16a34a' : '#dc2626'};">
          ${isSettled ? (isEnglish ? 'SETTLED (৳0)' : 'পরিশোধিত (৳০)') : '৳${netDue.toStringAsFixed(0)}'}
        </div>
      </td>
    </tr>
  </table>

  <!-- Running Balance Statement Table -->
  <table class="ledger-table">
    <thead>
      <tr>
        <th style="width: 14%; text-align: center;">${isEnglish ? 'Date' : 'তারিখ'}</th>
        <th style="width: 36%; text-align: left;">${isEnglish ? 'Description / Particulars' : 'বিবরণ'}</th>
        <th style="width: 16%; text-align: center;">${isEnglish ? 'Ref / Chalan' : 'চালান/ভাউচার'}</th>
        <th style="width: 11%; text-align: right;">${isEnglish ? 'Debit (৳)' : 'ডেবিট (বিল ৳)'}</th>
        <th style="width: 11%; text-align: right;">${isEnglish ? 'Credit (৳)' : 'ক্রেডিট (জমা ৳)'}</th>
        <th style="width: 12%; text-align: right;">${isEnglish ? 'Balance (৳)' : 'জের (বকেয়া ৳)'}</th>
      </tr>
    </thead>
    <tbody>
      $tableRows
      <!-- Total Summary Row -->
      <tr class="total-row">
        <td colspan="3" style="text-align: right; padding-right: 12px;">
          ${isEnglish ? 'TOTAL & CLOSING BALANCE:' : 'সর্বমোট হিসাব ও সমাপনী জের:'}
        </td>
        <td style="text-align: right; color: #1e3a8a;">৳${totalBilled.toStringAsFixed(0)}</td>
        <td style="text-align: right; color: #16a34a;">৳${totalPaid.toStringAsFixed(0)}</td>
        <td style="text-align: right; color: ${isSettled ? '#16a34a' : '#dc2626'}; font-weight: 800;">
          ৳${netDue.toStringAsFixed(0)}
        </td>
      </tr>
    </tbody>
  </table>

  <!-- Amount in Words -->
  <div class="words-box">
    <strong>${isEnglish ? 'In Words:' : 'কথায়:'}</strong> $inWords
  </div>

  <!-- Signatures -->
  <table class="sign-table">
    <tr>
      <td style="width: 50%; vertical-align: top;">
        <div class="sign-line"></div>
        <div class="sign-text">${isEnglish ? 'Customer Signature' : 'গ্রাহকের স্বাক্ষর'}</div>
      </td>
      <td style="width: 50%; text-align: right; vertical-align: top;">
        <div class="sign-line" style="margin-left: auto;"></div>
        <div class="sign-text">${isEnglish ? 'Authorized Signatory & Seal' : 'কর্তৃপক্ষের স্বাক্ষর ও সিল'}</div>
      </td>
    </tr>
  </table>

  <!-- Footer Notice -->
  <div class="footer-notice">
    ${isEnglish ? 'This is a computer generated account statement. Please notify any discrepancies within 7 business days.' : 'বিশেষ দ্রষ্টব্য: হিসাব সংক্রান্ত কোনো আপত্তি থাকলে অনুগ্রহ করে ৭ কার্যদিবসের মধ্যে অবহিত করবেন।'}
  </div>

</div>
</body>
</html>
''';
  }
}
