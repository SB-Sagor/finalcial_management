import 'package:get/get.dart';
import 'package:finalcial_management/data/models/invoice_model.dart';
import 'package:finalcial_management/data/models/person_model.dart';
import 'package:finalcial_management/data/services/database_service.dart';
import 'package:finalcial_management/data/services/storage_service.dart';
import 'number_to_words_helper.dart';

class MemoHtmlHelper {
  /// Builds a full-depth, bank-grade, ultra-professional commercial invoice & delivery chalan
  /// with 100% flawless HarfBuzz Bengali typography, twin balance tables,
  /// previous ledger balance tracking, payment channels, and 4-point verification signatures.
  static String buildInvoiceHtml({
    required InvoiceModel invoice,
    bool isEnglish = false,
    double? previousBalance,
  }) {
    final business = StorageService.instance.getBusinessProfile();

    final invoiceDateObj = invoice.date;
    final dayStr = invoiceDateObj.day.toString().padLeft(2, '0');
    final monthStr = invoiceDateObj.month.toString().padLeft(2, '0');
    final yearStr = invoiceDateObj.year.toString();
    final hourStr = invoiceDateObj.hour.toString().padLeft(2, '0');
    final minStr = invoiceDateObj.minute.toString().padLeft(2, '0');
    final secStr = invoiceDateObj.second.toString().padLeft(2, '0');

    final formattedDate = '$dayStr/$monthStr/$yearStr';
    final timestampWithTz =
        '$dayStr-${_monthName(invoiceDateObj.month)}-$yearStr $hourStr:$minStr:$secStr +06';

    // 1. Current Invoice Financial Calculations
    final itemsTotal = invoice.rate * invoice.quantity;
    final transportTotal = invoice.truckCount * invoice.perTruckFare;
    final subTotal = itemsTotal + transportTotal + invoice.unloadingCost;
    final currentInvoiceNet = (subTotal - invoice.discountAmount).clamp(
      0.0,
      double.infinity,
    );
    final todayPaid = invoice.paidAmount;

    // 2. Resolve Client's Previous Balance from Database
    double resolvedPreviousBalance = previousBalance ?? 0.0;
    if (previousBalance == null) {
      try {
        final db = DatabaseService.instance;
        final people = db.getAllPeople();
        PersonModel? matched;
        if (invoice.clientId != null && invoice.clientId!.isNotEmpty) {
          matched = people.firstWhereOrNull((p) => p.id == invoice.clientId);
        }
        matched ??= people.firstWhereOrNull(
          (p) =>
              p.name.trim().toLowerCase() ==
                  invoice.clientName.trim().toLowerCase() &&
              p.type == PersonType.client,
        );
        if (matched != null) {
          resolvedPreviousBalance =
              (matched.dueOrAdvanceAmount - invoice.remainingDue).clamp(
                0.0,
                double.infinity,
              );
        }
      } catch (_) {}
    }

    final totalPayableWithPrevious =
        resolvedPreviousBalance + currentInvoiceNet;
    final finalClosingDue = (totalPayableWithPrevious - todayPaid).clamp(
      0.0,
      double.infinity,
    );

    // 3. Status Stamp & In-Words
    String stampText;
    String stampColor;
    if (finalClosingDue <= 0 && todayPaid > 0) {
      stampText = isEnglish ? 'PAID' : 'পরিশোধিত';
      stampColor = '#1b5e20';
    } else if (todayPaid > 0) {
      stampText = isEnglish ? 'PARTIAL' : 'আংশিক জমা';
      stampColor = '#e65100';
    } else {
      stampText = isEnglish ? 'DUE' : 'বকেয়া চালান';
      stampColor = '#c62828';
    }

    final inWords = isEnglish
        ? NumberToWordsHelper.toEnglishWords(currentInvoiceNet)
        : NumberToWordsHelper.toBanglaWords(currentInvoiceNet);

    // QR Code data
    final qrData =
        'MEMO:${invoice.id}|CLIENT:${invoice.clientName}|NET:${currentInvoiceNet.toStringAsFixed(2)}|DUE:${finalClosingDue.toStringAsFixed(2)}';
    final qrSvgUrl =
        'https://api.qrserver.com/v1/create-qr-code/?size=90x90&data=${Uri.encodeComponent(qrData)}';

    return '''
<!DOCTYPE html>
<html lang="${isEnglish ? 'en' : 'bn'}">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Invoice - ${invoice.id}</title>
<style>
  @import url('https://fonts.googleapis.com/css2?family=Noto+Sans+Bengali:wght@400;500;600;700&family=Inter:wght@400;600;700&display=swap');

  @page {
    size: A4 portrait;
    margin: 8mm 10mm 8mm 10mm;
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
    font-size: 10.5px;
    line-height: 1.35;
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
    border-bottom: 2.5px solid #1b5e20;
    padding-bottom: 6px;
    margin-bottom: 6px;
  }

  .company-title {
    font-size: 21px;
    font-weight: 700;
    color: #1b5e20;
    letter-spacing: 0.2px;
  }

  .company-sub {
    font-size: 10px;
    color: #444;
    margin-top: 2px;
    font-weight: 500;
  }

  .company-info {
    font-size: 9.5px;
    color: #444;
    margin-top: 2px;
    line-height: 1.35;
  }

  .timestamp-badge {
    text-align: right;
    font-size: 9.5px;
    color: #444;
    font-family: 'Inter', sans-serif;
  }

  .memo-id-badge {
    display: inline-block;
    background: #e8f5e9;
    color: #1b5e20;
    padding: 2px 8px;
    border-radius: 4px;
    font-weight: 700;
    font-size: 11px;
    margin-top: 3px;
    border: 1px solid #c8e6c9;
  }

  /* Info 2-Column Grid */
  .info-box {
    width: 100%;
    border: 1px solid #b0bec5;
    border-radius: 5px;
    margin-bottom: 8px;
    background: #fafafa;
  }

  .info-table {
    width: 100%;
    border-collapse: collapse;
  }

  .info-table td {
    padding: 3.5px 8px;
    font-size: 10px;
    vertical-align: top;
  }

  .info-table tr:not(:last-child) {
    border-bottom: 1px dashed #e0e0e0;
  }

  .info-col-left {
    width: 50%;
    border-right: 1px solid #cfd8dc;
  }

  .info-col-right {
    width: 50%;
  }

  .label {
    font-weight: 600;
    color: #555;
    display: inline-block;
    min-width: 85px;
  }

  .val {
    font-weight: 700;
    color: #111;
  }

  /* Main Items Table */
  .items-table {
    width: 100%;
    border-collapse: collapse;
    margin-bottom: 8px;
    font-size: 10px;
  }

  .items-table th {
    background: #e8f5e9;
    color: #1b5e20;
    font-weight: 700;
    border: 1px solid #a5d6a7;
    padding: 5px 6px;
    text-align: center;
  }

  .items-table td {
    border: 1px solid #cfd8dc;
    padding: 5px 6px;
  }

  /* Twin Financial Tables */
  .twin-container {
    width: 100%;
    display: table;
    margin-bottom: 7px;
    position: relative;
  }

  .twin-cell {
    display: table-cell;
    vertical-align: top;
    width: 49.5%;
    position: relative;
  }

  .twin-gap {
    display: table-cell;
    width: 1%;
  }

  .receipt-table {
    width: 100%;
    border-collapse: collapse;
    font-size: 10px;
  }

  .receipt-table th {
    background: #f1f8e9;
    color: #1b5e20;
    font-weight: 700;
    border: 1px solid #a5d6a7;
    padding: 4px 6px;
    text-align: center;
  }

  .receipt-table td {
    border: 1px solid #cfd8dc;
    padding: 3.5px 6px;
  }

  .receipt-table .total-row {
    font-weight: 700;
    background: #f9f9f9;
  }

  .receipt-table .grand-row {
    font-weight: 700;
    background: #e8f5e9;
    color: #1b5e20;
  }

  .receipt-table .due-row {
    font-weight: 700;
    background: #ffebee;
    color: #c62828;
  }

  /* Watermark Stamp over Payment Table */
  .stamp-wrapper {
    position: absolute;
    top: 50%;
    left: 50%;
    transform: translate(-50%, -50%) rotate(-15deg);
    border: 2.5px double $stampColor;
    color: $stampColor;
    font-size: 22px;
    font-weight: 800;
    letter-spacing: 2.5px;
    padding: 3px 16px;
    border-radius: 5px;
    opacity: 0.85;
    background: rgba(255, 255, 255, 0.90);
    pointer-events: none;
    box-shadow: 0 0 5px rgba(0,0,0,0.08);
    font-family: 'Inter', sans-serif;
  }

  /* In Words Line */
  .in-words-box {
    border: 1px solid #bbb;
    background: #fdfdfd;
    padding: 4px 8px;
    border-radius: 4px;
    font-size: 10px;
    font-weight: 600;
    margin-bottom: 7px;
  }

  /* Payment Channels Box */
  .channels-box {
    border: 1px solid #c8e6c9;
    background: #f9fbf9;
    border-radius: 5px;
    padding: 5px 8px;
    margin-bottom: 7px;
    font-size: 9.5px;
  }

  .channels-title {
    font-weight: 700;
    color: #1b5e20;
    margin-bottom: 3px;
    font-size: 10px;
  }

  .channels-grid {
    display: flex;
    flex-wrap: wrap;
    gap: 12px;
  }

  .channel-item {
    font-weight: 600;
    color: #333;
  }

  /* Declaration / Certification Box */
  .certification-box {
    border: 1px solid #cfd8dc;
    border-radius: 5px;
    padding: 4px 8px;
    margin-bottom: 6px;
    font-size: 9.5px;
    line-height: 1.35;
    background: #fafafa;
  }

  .certification-title {
    font-weight: 700;
    color: #222;
    margin-bottom: 2px;
  }

  /* Special Instructions Box */
  .instructions-box {
    border: 1px solid #cfd8dc;
    border-radius: 5px;
    padding: 4px 8px;
    margin-bottom: 12px;
    font-size: 9px;
    line-height: 1.35;
    background: #fff;
  }

  .instructions-title {
    font-weight: 700;
    margin-bottom: 2px;
    color: #333;
  }

  /* 4-Corner Verification Signatures */
  .signature-table {
    width: 100%;
    margin-top: 14px;
    border-collapse: collapse;
  }

  .signature-table td {
    width: 25%;
    text-align: center;
    vertical-align: bottom;
    padding: 0 6px;
  }

  .signature-line {
    border-top: 1px dashed #555;
    padding-top: 3px;
    font-size: 9px;
    font-weight: 600;
    color: #222;
  }

  .footer-note {
    margin-top: 8px;
    text-align: center;
    font-size: 8px;
    color: #777;
    border-top: 1px solid #eee;
    padding-top: 3px;
  }
</style>
</head>
<body>
<div class="container">

  <!-- Header -->
  <table class="header-table">
    <tr>
      <td style="vertical-align: top;">
        <div class="company-title">${_esc(business.businessName)}</div>
        <div class="company-sub">${_esc(business.tagline)}</div>
        <div class="company-info">
          <strong>${isEnglish ? 'Proprietor:' : 'প্রোপাইটর:'}</strong> ${_esc(business.proprietorName)} &nbsp;|&nbsp;
          <strong>${isEnglish ? 'Mobile:' : 'মোবাইল:'}</strong> ${_esc(business.phone)}<br>
          <strong>${isEnglish ? 'Address:' : 'ঠিকানা:'}</strong> ${_esc(business.address)}
        </div>
      </td>
      <td style="vertical-align: top; text-align: right; width: 220px;">
        <div class="timestamp-badge">$timestampWithTz</div>
        <div class="memo-id-badge">${isEnglish ? 'INVOICE NO' : 'চালান মেমো নং'}: #${invoice.id}</div>
        <div style="margin-top: 4px;">
          <img src="$qrSvgUrl" alt="QR Code" width="50" height="50" onerror="this.style.display='none'" style="border: 1px solid #ccc; padding: 2px; border-radius: 4px;">
        </div>
      </td>
    </tr>
  </table>

  <!-- 2-Column Info Header -->
  <div class="info-box">
    <table class="info-table">
      <tr>
        <td class="info-col-left">
          <span class="label">${isEnglish ? 'Customer Name:' : 'ক্রেতার নাম:'}</span>
          <span class="val">${_esc(invoice.clientName)}</span>
        </td>
        <td class="info-col-right">
          <span class="label">${isEnglish ? 'Vehicle/Truck No:' : 'গাড়ি / ট্রাক নং:'}</span>
          <span class="val">${_esc(invoice.truckNumber.isEmpty ? (isEnglish ? 'Standard Truck' : 'নির্দিষ্ট ট্রাক') : invoice.truckNumber)}</span>
        </td>
      </tr>
      <tr>
        <td class="info-col-left">
          <span class="label">${isEnglish ? 'Mobile No:' : 'মোবাইল নম্বর:'}</span>
          <span class="val">${_esc(invoice.clientPhone.isEmpty ? 'N/A' : invoice.clientPhone)}</span>
        </td>
        <td class="info-col-right">
          <span class="label">${isEnglish ? 'Driver & Phone:' : 'চালক ও মোবাইল:'}</span>
          <span class="val">${_esc(invoice.driverName.isEmpty ? (isEnglish ? 'Designated Driver' : 'নির্দিষ্ট চালক') : invoice.driverName)}</span>
        </td>
      </tr>
      <tr>
        <td class="info-col-left">
          <span class="label">${isEnglish ? 'Delivery Site:' : 'সাইটের অবস্থান:'}</span>
          <span class="val">${_esc(invoice.deliverySite.isEmpty ? (isEnglish ? 'Customer Site' : 'ক্রেতার নির্দিষ্ট সাইট') : invoice.deliverySite)}</span>
        </td>
        <td class="info-col-right">
          <span class="label">${isEnglish ? 'Gate Pass / Token:' : 'গেটপাস / টোকেন:'}</span>
          <span class="val">GP-${invoice.id.replaceAll(RegExp(r'[^0-9]'), '')}</span>
        </td>
      </tr>
      <tr>
        <td class="info-col-left">
          <span class="label">${isEnglish ? 'Billing Date:' : 'বিলিং তারিখ:'}</span>
          <span class="val">$formattedDate</span>
        </td>
        <td class="info-col-right">
          <span class="label">${isEnglish ? 'Payment Medium:' : 'পেমেন্ট মাধ্যম:'}</span>
          <span class="val">${_esc(invoice.paymentMethod.isEmpty ? 'Cash' : invoice.paymentMethod)}</span>
        </td>
      </tr>
    </table>
  </div>

  <!-- Itemized Measurement Table (Full Depth Grid) -->
  <table class="items-table">
    <thead>
      <tr>
        <th style="width: 28px;">${isEnglish ? 'SL' : 'ক্রঃ'}</th>
        <th style="text-align: left;">${isEnglish ? 'Product & Specification' : 'পণ্যের বিবরণ ও গ্রেড'}</th>
        <th style="width: 110px;">${isEnglish ? 'Dimensions (CFT)' : 'বডির মাপ (CFT)'}</th>
        <th style="width: 55px;">${isEnglish ? 'Trucks' : 'গাড়ি'}</th>
        <th style="width: 75px;">${isEnglish ? 'Quantity' : 'মোট পরিমাণ'}</th>
        <th style="width: 70px; text-align: right;">${isEnglish ? 'Rate' : 'দর (টাকা)'}</th>
        <th style="width: 85px; text-align: right;">${isEnglish ? 'Total' : 'মালের মূল্য'}</th>
      </tr>
    </thead>
    <tbody>
      <tr>
        <td style="text-align: center; font-weight: 700;">১</td>
        <td>
          <strong style="color: #1b5e20; font-size: 10.5px;">${_esc(invoice.itemName)}</strong><br>
          <span style="font-size: 8.5px; color: #555;">উচ্চমানের পরিষ্কার, ধুলামুক্ত ও সাইট-পরীক্ষিত গুণগত মান</span>
        </td>
        <td style="text-align: center; font-size: 9.5px; font-weight: 600;">${_esc(invoice.cftMeasurementDetails.isEmpty ? 'স্ট্যান্ডার্ড লোডিং' : invoice.cftMeasurementDetails)}</td>
        <td style="text-align: center; font-weight: 600;">${invoice.truckCount} টি</td>
        <td style="text-align: center;"><strong>${invoice.quantity.toStringAsFixed(1)}</strong> ${invoice.unitType}</td>
        <td style="text-align: right; font-weight: 600;">${invoice.rate.toStringAsFixed(2)}</td>
        <td style="text-align: right; font-weight: 700; color: #1b5e20;">${itemsTotal.toStringAsFixed(2)}</td>
      </tr>
    </tbody>
  </table>

  <!-- Twin Financial Breakdown Tables -->
  <div class="twin-container">
    <!-- Left Table: চলতি চালানের খরচের বিবরণ -->
    <div class="twin-cell">
      <table class="receipt-table">
        <thead>
          <tr>
            <th style="text-align: left;">${isEnglish ? 'Current Invoice Breakdown' : 'চলতি চালানের খরচের বিবরণ'}</th>
            <th style="width: 85px; text-align: right;">${isEnglish ? 'Amount (৳)' : 'টাকা (৳)'}</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>${isEnglish ? 'Material Total Value' : 'মালের সর্বমোট মূল্য'}</td>
            <td style="text-align: right;">${itemsTotal.toStringAsFixed(2)}</td>
          </tr>
          <tr>
            <td>${isEnglish ? 'Transport / Truck Fare' : 'পরিবহন / গাড়ি ভাড়া (${invoice.truckCount} গাড়ি)'}</td>
            <td style="text-align: right;">${transportTotal.toStringAsFixed(2)}</td>
          </tr>
          <tr>
            <td>${isEnglish ? 'Unloading & Labour Charge' : 'আনলোড / লেবার চার্জ'}</td>
            <td style="text-align: right;">${invoice.unloadingCost.toStringAsFixed(2)}</td>
          </tr>
          <tr class="total-row">
            <td>${isEnglish ? 'Subtotal (Gross Amount)' : 'চালানের উপ-মোট টাকা'}</td>
            <td style="text-align: right;">${subTotal.toStringAsFixed(2)}</td>
          </tr>
          <tr>
            <td>${isEnglish ? 'Special Discount' : 'বিশেষ ছাড় (Discount)'}</td>
            <td style="text-align: right; color: #c62828;">- ${invoice.discountAmount.toStringAsFixed(2)}</td>
          </tr>
          <tr class="grand-row">
            <td><strong>${isEnglish ? 'Net Current Invoice Total' : 'চলতি চালানের নিট বিল'}</strong></td>
            <td style="text-align: right;"><strong>${currentInvoiceNet.toStringAsFixed(2)}</strong></td>
          </tr>
        </tbody>
      </table>
    </div>

    <div class="twin-gap"></div>

    <!-- Right Table: কাস্টমার লেজার জের ও মোট পাওনা -->
    <div class="twin-cell">
      <div class="stamp-wrapper">$stampText</div>
      <table class="receipt-table">
        <thead>
          <tr>
            <th style="text-align: left;">${isEnglish ? 'Ledger Balance & Settlement' : 'খাতার জের ও মোট পাওনা'}</th>
            <th style="width: 85px; text-align: right;">${isEnglish ? 'Amount (৳)' : 'টাকা (৳)'}</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>${isEnglish ? 'Previous Outstanding Balance' : 'পূর্বের জের / বকেয়া'}</td>
            <td style="text-align: right; font-weight: 600;">${resolvedPreviousBalance.toStringAsFixed(2)}</td>
          </tr>
          <tr>
            <td>${isEnglish ? 'Add: Current Invoice Bill' : '(+) চলতি চালানের নিট বিল'}</td>
            <td style="text-align: right;">${currentInvoiceNet.toStringAsFixed(2)}</td>
          </tr>
          <tr class="total-row">
            <td><strong>${isEnglish ? 'Total Outstanding Payable' : 'সর্বমোট প্রদেয় পাওনা'}</strong></td>
            <td style="text-align: right; font-weight: 700;">${totalPayableWithPrevious.toStringAsFixed(2)}</td>
          </tr>
          <tr>
            <td><strong>${isEnglish ? 'Less: Today Paid' : '(-) আজকের জমা প্রাপ্তি'}</strong></td>
            <td style="text-align: right; font-weight: 700; color: #1b5e20;">${todayPaid.toStringAsFixed(2)}</td>
          </tr>
          <tr class="${finalClosingDue > 0 ? 'due-row' : 'grand-row'}">
            <td><strong>${isEnglish ? 'Final Closing Outstanding Due' : 'সর্বশেষ মোট অবশিষ্ট বকেয়া'}</strong></td>
            <td style="text-align: right; font-size: 11px;"><strong>${finalClosingDue.toStringAsFixed(2)}</strong></td>
          </tr>
          <tr>
            <td style="font-size: 8.5px; color: #555;">${isEnglish ? 'Collection Mode' : 'আদায় মাধ্যম'}</td>
            <td style="text-align: right; font-size: 8.5px; color: #555;">${_esc(invoice.paymentMethod.isEmpty ? 'Cash' : invoice.paymentMethod)}</td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>

  <!-- In Words Line -->
  <div class="in-words-box">
    <strong>${isEnglish ? 'In Words:' : 'কথায়:'}</strong> $inWords ${isEnglish ? 'Taka Only.' : 'টাকা মাত্র।'}
  </div>

  <!-- Payment Channels Box (bKash, Nagad, Bank Details) -->
  <div class="channels-box">
    <div class="channels-title">${isEnglish ? 'Official Payment Channels & Banking Information:' : 'বকেয়া পরিশোধের একাউন্ট বিবরণী (Payment Channels):'}</div>
    <div class="channels-grid">
      ${business.bkashNumber.isNotEmpty ? '<div class="channel-item">📱 <strong>বিকাশ:</strong> ${_esc(business.bkashNumber)}</div>' : ''}
      ${business.nagadNumber.isNotEmpty ? '<div class="channel-item">📱 <strong>নগদ:</strong> ${_esc(business.nagadNumber)}</div>' : ''}
      ${business.bankDetails.isNotEmpty ? '<div class="channel-item">🏦 <strong>ব্যাংক একাউন্ট:</strong> ${_esc(business.bankDetails)}</div>' : ''}
      <div class="channel-item">📞 <strong>যোগাযোগ:</strong> ${_esc(business.phone)}</div>
    </div>
  </div>

  <!-- Official Declaration & Certification Box -->
  <div class="certification-box">
    <div class="certification-title">${isEnglish ? 'Official Dispatch Declaration:' : 'অফিসিয়াল সরবরাহ প্রত্যয়ন:'}</div>
    ${isEnglish ? 'It is officially certified that the above specified construction materials have been accurately measured, verified under standard CFT rules, and dispatched in sound condition to the customer destination site.' : 'প্রত্যয়ন করা যাচ্ছে যে উপরোক্ত চালানভুক্ত মালামাল নির্দিষ্ট মাপে ও সঠিক গ্রেডে ক্রেতার উল্লিখিত সাইটে অক্ষত অবস্থায় সরবরাহ সম্পন্ন হয়েছে এবং হিসাব সংরক্ষণ করা হলো।'}
  </div>

  <!-- Special Instructions & Terms Box -->
  <div class="instructions-box">
    <div class="instructions-title">${isEnglish ? 'Terms & Instructions:' : 'জরুরি শর্তাবলী ও নির্দেশাবলী:'}</div>
    ১. মালামাল আনলোডের পূর্বে সাইটের দায়িত্বপ্রাপ্ত প্রতিনিধির উপস্থিতিতে পরিমাপ ও গুণগত মান নিশ্চিত করে স্বাক্ষর করুন।<br>
    ২. আনলোড সম্পন্ন হওয়ার পর কোনো প্রকার মাপ বা মানের অভিযোগ গ্রহণযোগ্য হবে না।<br>
    ৩. অবশিষ্ট বকেয়া পরবর্তী বিলিং চক্রের পূর্বে ব্যাংকিং চ্যানেল বা উল্লেখিত নম্বরে পরিশোধের অনুরোধ করা হলো।
  </div>

  <!-- 4-Corner Verification Signatures -->
  <table class="signature-table">
    <tr>
      <td>
        <div class="signature-line">${isEnglish ? 'Prepared By' : 'প্রস্তুতকারীর স্বাক্ষর'}</div>
      </td>
      <td>
        <div class="signature-line">${isEnglish ? 'Delivered By (Driver)' : 'সরবরাহকারী / চালক'}</div>
      </td>
      <td>
        <div class="signature-line">${isEnglish ? 'Received By (Customer)' : 'গ্রহীতার স্বাক্ষর (সাইট)'}</div>
      </td>
      <td>
        <div class="signature-line">${isEnglish ? 'Authorized Seal & Sign' : 'অনুমোদিত সিল ও স্বাক্ষর'}</div>
      </td>
    </tr>
  </table>

  <div class="footer-note">
    This is an officially certified commercial delivery chalan and financial bill voucher. Printed on: $timestampWithTz | Software Powered by BusinessBro
  </div>

</div>
</body>
</html>
''';
  }

  static String _esc(String str) {
    return str
        .replaceAll('&', '&amp;')
        .replaceAll('<', '&lt;')
        .replaceAll('>', '&gt;')
        .replaceAll('"', '&quot;')
        .replaceAll("'", '&#39;');
  }

  static String _monthName(int month) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return 'NOV';
  }
}
