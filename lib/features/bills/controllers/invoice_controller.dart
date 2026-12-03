import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:bangla_pdf/bangla_pdf.dart' hide Text;
import '../../../utils/helpers/number_to_words_helper.dart';
import '../../../utils/helpers/memo_html_helper.dart';
import '../../../utils/helpers/safe_bangla_shaper.dart';
import 'package:finalcial_management/data/models/invoice_model.dart';
import 'package:finalcial_management/data/models/person_model.dart';
import 'package:finalcial_management/data/models/transaction_model.dart';
import 'package:finalcial_management/data/services/storage_service.dart';
import 'package:finalcial_management/data/repositories/invoice_repository.dart';
import 'package:finalcial_management/data/repositories/ledger_repository.dart';
import 'package:finalcial_management/data/repositories/people_repository.dart';
import 'package:finalcial_management/features/dashboard/screens/reports/controllers/ledger_controller.dart';
import '../../people/controllers/people_controller.dart';

class InvoiceController extends GetxController {
  static InvoiceController get instance => Get.find<InvoiceController>();

  final InvoiceRepository invoiceRepository = InvoiceRepositoryImpl();
  final LedgerRepository ledgerRepository = LedgerRepositoryImpl();
  final PeopleRepository peopleRepository = PeopleRepositoryImpl();

  // Form Controllers
  final clientNameController = TextEditingController();
  final clientPhoneController = TextEditingController();
  final deliverySiteController = TextEditingController();
  final truckNumberController = TextEditingController();
  final driverNameController = TextEditingController();
  final itemNameController = TextEditingController();
  final rateController = TextEditingController();
  final quantityController = TextEditingController();
  final truckCountController = TextEditingController(text: '1');
  final perTruckFareController = TextEditingController();
  final unloadingCostController = TextEditingController();
  final discountAmountController = TextEditingController();
  final paidAmountController = TextEditingController();

  // Observables
  final RxString selectedUnitType = 'CFT'.obs;
  final RxString selectedPaymentMethod = 'Cash'.obs;
  final RxString memoLanguage = 'bn'.obs; // 'bn' (Bangla format) or 'en' (English format)

  final RxDouble materialsTotal = 0.0.obs;
  final RxDouble transportTotal = 0.0.obs;
  final RxDouble subTotal = 0.0.obs;
  final RxDouble grandTotal = 0.0.obs;
  final RxDouble remainingDue = 0.0.obs;
  final RxDouble clientPreviousDue = 0.0.obs;

  final RxList<InvoiceModel> allInvoices = <InvoiceModel>[].obs;
  final Rx<InvoiceModel?> currentInvoice = Rx<InvoiceModel?>(null);

  String? selectedClientId;
  String currentInvoiceId = '';
  String cftMeasurementDetails = '';
  double _singleTruckCft = 0.0;

  @override
  void onInit() {
    super.onInit();
    // Default memo language follows app language
    final appLang = StorageService.instance.getLanguage();
    memoLanguage.value = (appLang == 'en') ? 'en' : 'bn';
    loadAllInvoices();
  }

  void loadAllInvoices() {
    allInvoices.assignAll(invoiceRepository.getAllInvoices());
  }

  void setMemoLanguage(String lang) {
    memoLanguage.value = lang;
  }

  void setUnitType(String unit) {
    selectedUnitType.value = unit;
    calculateInvoice();
  }

  void setPaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  void onClientSelected(String name, [String? phone]) {
    clientNameController.text = name;
    final people = peopleRepository.getAllPeople();
    final match = people.firstWhereOrNull((p) =>
        p.name.trim().toLowerCase() == name.trim().toLowerCase() &&
        p.type == PersonType.client);

    selectedClientId = match?.id;

    if (phone != null && phone.isNotEmpty) {
      clientPhoneController.text = phone;
    } else if (match != null && match.phone.isNotEmpty) {
      clientPhoneController.text = match.phone;
    }

    if (match != null) {
      if (match.projectOrRole.isNotEmpty && deliverySiteController.text.isEmpty) {
        deliverySiteController.text = match.projectOrRole;
      }
      clientPreviousDue.value = match.dueOrAdvanceAmount;
    } else {
      clientPreviousDue.value = 0.0;
    }
  }

  void calculateInvoice() {
    final double rate = double.tryParse(rateController.text.trim()) ?? 0.0;
    final int truckCount = int.tryParse(truckCountController.text.trim()) ?? 1;

    if (selectedUnitType.value == 'CFT' && _singleTruckCft > 0) {
      final double totalCft = _singleTruckCft * truckCount;
      quantityController.text = totalCft.toStringAsFixed(2);
    }

    final double qty = double.tryParse(quantityController.text.trim()) ?? 0.0;
    final double perTruckFare = double.tryParse(perTruckFareController.text.trim()) ?? 0.0;
    final double unloading = double.tryParse(unloadingCostController.text.trim()) ?? 0.0;
    final double discount = double.tryParse(discountAmountController.text.trim()) ?? 0.0;
    final double paid = double.tryParse(paidAmountController.text.trim()) ?? 0.0;

    materialsTotal.value = rate * qty;
    transportTotal.value = truckCount * perTruckFare;
    subTotal.value = materialsTotal.value + transportTotal.value + unloading;
    grandTotal.value = (subTotal.value - discount).clamp(0.0, double.infinity);
    remainingDue.value = (grandTotal.value - paid).clamp(0.0, double.infinity);
  }

  void updateCftDetails({
    required double lFt,
    required double lIn,
    required double wFt,
    required double wIn,
    required double hFt,
    required double hIn,
  }) {
    final double totalL = lFt + (lIn / 12);
    final double totalW = wFt + (wIn / 12);
    final double totalH = hFt + (hIn / 12);

    _singleTruckCft = totalL * totalW * totalH;

    cftMeasurementDetails =
        "${lFt.toStringAsFixed(0)}' ${lIn.toStringAsFixed(0)}\" x "
        "${wFt.toStringAsFixed(0)}' ${wIn.toStringAsFixed(0)}\" x "
        "${hFt.toStringAsFixed(0)}' ${hIn.toStringAsFixed(0)}\"";

    calculateInvoice();
  }

  Future<InvoiceModel> saveInvoiceRecord() async {
    final clientName = clientNameController.text.trim().isEmpty
        ? (memoLanguage.value == 'en' ? 'Walking Customer' : 'সাধারণ কাস্টমার')
        : clientNameController.text.trim();
    final clientPhone = clientPhoneController.text.trim();
    final deliverySite = deliverySiteController.text.trim();
    final truckNumber = truckNumberController.text.trim();
    final driverName = driverNameController.text.trim();

    final itemName = itemNameController.text.trim().isEmpty
        ? (memoLanguage.value == 'en' ? 'Construction Material' : 'নির্মাণ সামগ্রী')
        : itemNameController.text.trim();

    final rate = double.tryParse(rateController.text.trim()) ?? 0.0;
    final qty = double.tryParse(quantityController.text.trim()) ?? 0.0;
    final truckCount = int.tryParse(truckCountController.text.trim()) ?? 1;
    final perTruckFare = double.tryParse(perTruckFareController.text.trim()) ?? 0.0;
    final unloading = double.tryParse(unloadingCostController.text.trim()) ?? 0.0;
    final discount = double.tryParse(discountAmountController.text.trim()) ?? 0.0;
    final paid = double.tryParse(paidAmountController.text.trim()) ?? 0.0;

    final newId = 'BB-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    currentInvoiceId = newId;

    // Financial balance calculations
    final materials = rate * qty;
    final transport = truckCount * perTruckFare;
    final subTotalCalc = materials + transport + unloading;
    final grandTotalCalc = (subTotalCalc - discount).clamp(0.0, double.infinity);
    final invoiceRemainingDue = (grandTotalCalc - paid).clamp(0.0, double.infinity);

    // 1. Resolve or register client in directory
    String matchedClientId = selectedClientId ?? '';
    final people = peopleRepository.getAllPeople();

    PersonModel? matchedPerson;
    if (matchedClientId.isNotEmpty) {
      matchedPerson = people.firstWhereOrNull((p) => p.id == matchedClientId);
    }
    matchedPerson ??= people.firstWhereOrNull((p) =>
        p.name.trim().toLowerCase() == clientName.toLowerCase() &&
        p.type == PersonType.client);

    if (matchedPerson != null) {
      matchedClientId = matchedPerson.id;
      if (invoiceRemainingDue > 0) {
        final currentDue = matchedPerson.dueOrAdvanceAmount;
        await peopleRepository.updateDue(
          matchedPerson.id,
          currentDue + invoiceRemainingDue,
        );
      }
    } else {
      // Auto-register client in directory so invoices and future ledgers link accurately
      final newClientId = DateTime.now().millisecondsSinceEpoch.toString();
      matchedClientId = newClientId;
      await peopleRepository.addPerson(
        PersonModel(
          id: newClientId,
          name: clientName,
          phone: clientPhone,
          projectOrRole: deliverySite.isNotEmpty ? deliverySite : 'কাস্টমার',
          dueOrAdvanceAmount: invoiceRemainingDue,
          type: PersonType.client,
          isNew: true,
        ),
      );
    }

    if (Get.isRegistered<PeopleController>()) {
      PeopleController.instance.loadPeople();
    }

    final invoice = InvoiceModel(
      id: newId,
      clientId: matchedClientId,
      clientName: clientName,
      clientPhone: clientPhone,
      deliverySite: deliverySite,
      truckNumber: truckNumber,
      driverName: driverName,
      itemName: itemName,
      unitType: selectedUnitType.value,
      rate: rate,
      quantity: qty,
      truckCount: truckCount,
      perTruckFare: perTruckFare,
      unloadingCost: unloading,
      discountAmount: discount,
      paidAmount: paid,
      paymentMethod: selectedPaymentMethod.value,
      cftMeasurementDetails: cftMeasurementDetails,
      memoLanguage: memoLanguage.value,
      date: DateTime.now(),
    );

    currentInvoice.value = invoice;

    // 2. Persist invoice to local SQLite storage
    await invoiceRepository.saveInvoice(invoice);

    // 3. If payment received, record cash-in transaction into ledger with linking note
    if (paid > 0) {
      final tx = TransactionModel(
        id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        personId: matchedClientId,
        title: clientName,
        type: TransactionType.cashIn,
        category: 'বিল আদায় ($itemName)',
        amount: paid,
        paymentMethod: selectedPaymentMethod.value,
        date: DateTime.now(),
        note: 'INVOICE:$newId',
      );
      await ledgerRepository.addTransaction(tx);
      if (Get.isRegistered<LedgerController>()) {
        LedgerController.instance.loadLedgerData();
      }
    }

    loadAllInvoices();
    return invoice;
  }

  /// Delete an invoice with clean double-entry financial rollback:
  /// - Deletes invoice from DB
  /// - Deletes linked cash-in transactions (if payment was received)
  /// - Rolls back client's due balance (if remaining due was added)
  Future<void> deleteInvoiceRecord(InvoiceModel invoice) async {
    // 1. Delete invoice from DB
    await invoiceRepository.deleteInvoice(invoice.id);

    // 2. Rollback linked cashIn transactions if payment was made
    if (invoice.paidAmount > 0) {
      final allTx = ledgerRepository.getAllTransactions();
      final linkedTxList = allTx.where((tx) =>
          tx.note != null && tx.note!.contains(invoice.id)).toList();
      for (var tx in linkedTxList) {
        await ledgerRepository.deleteTransaction(tx.id);
      }
      if (Get.isRegistered<LedgerController>()) {
        LedgerController.instance.loadLedgerData();
      }
    }

    // 3. Rollback client due if invoice had remaining due
    if (invoice.remainingDue > 0) {
      final people = peopleRepository.getAllPeople();
      PersonModel? client;
      if (invoice.clientId != null && invoice.clientId!.isNotEmpty) {
        client = people.firstWhereOrNull((p) => p.id == invoice.clientId);
      }
      client ??= people.firstWhereOrNull((p) =>
          p.name.trim().toLowerCase() == invoice.clientName.trim().toLowerCase() &&
          p.type == PersonType.client);

      if (client != null) {
        final newDue = (client.dueOrAdvanceAmount - invoice.remainingDue).clamp(0.0, double.infinity);
        await peopleRepository.updateDue(client.id, newDue);
        if (Get.isRegistered<PeopleController>()) {
          PeopleController.instance.loadPeople();
        }
      }
    }

    loadAllInvoices();
  }

  /// Collect due payment against an existing invoice:
  /// - Updates invoice paidAmount and remainingDue
  /// - Inserts cashIn transaction into general ledger
  /// - Deducts paid amount from client's due in directory
  Future<bool> collectDuePayment({
    required InvoiceModel invoice,
    required double paymentAmount,
    required String paymentMethod,
    String? note,
  }) async {
    if (paymentAmount <= 0) {
      Get.snackbar('ত্রুটি', 'পরিশোধের পরিমাণ ০ এর বেশি হতে হবে',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade700,
          colorText: Colors.white);
      return false;
    }
    if (paymentAmount > invoice.remainingDue) {
      Get.snackbar(
        'ত্রুটি',
        'পরিশোধের পরিমাণ মোট বকেয়ার (৳${invoice.remainingDue.toStringAsFixed(0)}) চেয়ে বেশি হতে পারবে না',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade700,
        colorText: Colors.white,
      );
      return false;
    }

    // 1. Update invoice paidAmount
    final updatedInvoice = invoice.copyWith(
      paidAmount: invoice.paidAmount + paymentAmount,
    );
    await invoiceRepository.saveInvoice(updatedInvoice);

    // 2. Insert cashIn transaction into ledger
    final tx = TransactionModel(
      id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      personId: invoice.clientId,
      title: invoice.clientName,
      type: TransactionType.cashIn,
      category: 'বকেয়া বিল আদায় (${invoice.itemName})',
      amount: paymentAmount,
      paymentMethod: paymentMethod,
      date: DateTime.now(),
      note: 'DUE_PAYMENT:${invoice.id}${note != null && note.isNotEmpty ? ' - $note' : ''}',
    );
    await ledgerRepository.addTransaction(tx);

    // 3. Update client due balance in people directory
    final people = peopleRepository.getAllPeople();
    PersonModel? client;
    if (invoice.clientId != null && invoice.clientId!.isNotEmpty) {
      client = people.firstWhereOrNull((p) => p.id == invoice.clientId);
    }
    client ??= people.firstWhereOrNull((p) =>
        p.name.trim().toLowerCase() == invoice.clientName.trim().toLowerCase() &&
        p.type == PersonType.client);

    if (client != null) {
      final newDue = (client.dueOrAdvanceAmount - paymentAmount).clamp(0.0, double.infinity);
      await peopleRepository.updateDue(client.id, newDue);
    }

    // 4. Refresh controllers
    loadAllInvoices();
    if (Get.isRegistered<LedgerController>()) {
      LedgerController.instance.loadLedgerData();
    }
    if (Get.isRegistered<PeopleController>()) {
      PeopleController.instance.loadPeople();
    }

    Get.snackbar(
      'সফল',
      '৳${paymentAmount.toStringAsFixed(0)} বকেয়া জমা সফল হয়েছে',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF2E7D32),
      colorText: Colors.white,
    );
    return true;
  }

  /// Generates a comprehensive, bank-grade cash memo / delivery chalan PDF
  /// with 100% smooth Bengali typography (HarfBuzz Chromium Engine on Android/iOS, with safe Pure Dart fallback).
  Future<Uint8List> generatePdfData({String? langOverride, InvoiceModel? invoiceOverride}) async {
    final invoice = invoiceOverride ?? currentInvoice.value;
    final lang = langOverride ?? (invoice?.memoLanguage ?? memoLanguage.value);
    final isEnglish = lang == 'en';

    final effectiveInvoice = invoice ??
        InvoiceModel(
          id: currentInvoiceId.isNotEmpty ? currentInvoiceId : 'BB-${DateTime.now().year}-001',
          clientName: clientNameController.text.trim().isEmpty
              ? (isEnglish ? 'Walking Customer' : 'সাধারণ কাস্টমার')
              : clientNameController.text.trim(),
          clientPhone: clientPhoneController.text.trim(),
          deliverySite: deliverySiteController.text.trim(),
          truckNumber: truckNumberController.text.trim(),
          driverName: driverNameController.text.trim(),
          itemName: itemNameController.text.trim().isEmpty
              ? (isEnglish ? 'Sylhet Vitti Sand' : 'সিলেট ভিটি বালু')
              : itemNameController.text.trim(),
          unitType: selectedUnitType.value,
          rate: double.tryParse(rateController.text.trim()) ?? 0.0,
          quantity: double.tryParse(quantityController.text.trim()) ?? 0.0,
          truckCount: int.tryParse(truckCountController.text.trim()) ?? 1,
          perTruckFare: double.tryParse(perTruckFareController.text.trim()) ?? 0.0,
          unloadingCost: double.tryParse(unloadingCostController.text.trim()) ?? 0.0,
          discountAmount: double.tryParse(discountAmountController.text.trim()) ?? 0.0,
          paidAmount: double.tryParse(paidAmountController.text.trim()) ?? 0.0,
          paymentMethod: selectedPaymentMethod.value,
          cftMeasurementDetails: cftMeasurementDetails,
          date: DateTime.now(),
          memoLanguage: lang,
        );

    // 1. Try Native OS Chromium/WebKit Printing Engine (exact replica of reference voucher with HarfBuzz)
    try {
      final info = await Printing.info();
      if (info.canConvertHtml) {
        final html = MemoHtmlHelper.buildInvoiceHtml(
          invoice: effectiveInvoice,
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
      debugPrint('Printing.convertHtml fallback: $e');
    }

    // 2. Pure Dart PDF Generation fallback with SafeBanglaShaper
    return _generatePureDartPdf(effectiveInvoice, isEnglish);
  }

  Future<Uint8List> _generatePureDartPdf(InvoiceModel? invoice, bool isEnglish) async {
    final pdf = pw.Document();
    final business = StorageService.instance.getBusinessProfile();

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

    // Data values from invoice or live form controllers
    final clientName = invoice?.clientName ??
        (clientNameController.text.trim().isEmpty
            ? (isEnglish ? 'Walking Customer' : 'সাধারণ কাস্টমার')
            : clientNameController.text.trim());
    final clientPhone = invoice?.clientPhone ?? clientPhoneController.text.trim();
    final deliverySite = invoice?.deliverySite ?? deliverySiteController.text.trim();
    final truckNumber = invoice?.truckNumber ?? truckNumberController.text.trim();
    final driverName = invoice?.driverName ?? driverNameController.text.trim();
    final itemName = invoice?.itemName ??
        (itemNameController.text.trim().isEmpty
            ? (isEnglish ? 'Sylhet Vitti Sand' : 'সিলেট ভিটি বালু')
            : itemNameController.text.trim());

    final unitType = invoice?.unitType ?? selectedUnitType.value;
    final rate = invoice?.rate ?? (double.tryParse(rateController.text.trim()) ?? 0.0);
    final qty = invoice?.quantity ?? (double.tryParse(quantityController.text.trim()) ?? 0.0);
    final truckCount = invoice?.truckCount ?? (int.tryParse(truckCountController.text.trim()) ?? 1);
    final perTruckFare = invoice?.perTruckFare ?? (double.tryParse(perTruckFareController.text.trim()) ?? 0.0);
    final unloading = invoice?.unloadingCost ?? (double.tryParse(unloadingCostController.text.trim()) ?? 0.0);
    final discount = invoice?.discountAmount ?? (double.tryParse(discountAmountController.text.trim()) ?? 0.0);
    final paid = invoice?.paidAmount ?? (double.tryParse(paidAmountController.text.trim()) ?? 0.0);
    final paymentMethod = invoice?.paymentMethod ?? selectedPaymentMethod.value;

    final cftDetails = invoice?.cftMeasurementDetails ?? cftMeasurementDetails;
    final itemsTotal = rate * qty;
    final totalTransport = truckCount * perTruckFare;
    final subTotalVal = itemsTotal + totalTransport + unloading;
    final grandTotalVal = (subTotalVal - discount).clamp(0.0, double.infinity);
    final remainingDueVal = (grandTotalVal - paid).clamp(0.0, double.infinity);

    final invoiceNumber = invoice?.id ?? (currentInvoiceId.isNotEmpty ? currentInvoiceId : 'BB-${DateTime.now().year}-001');
    final invoiceDateObj = invoice?.date ?? DateTime.now();
    final invoiceDate = '${invoiceDateObj.day.toString().padLeft(2, '0')}/${invoiceDateObj.month.toString().padLeft(2, '0')}/${invoiceDateObj.year}';
    final invoiceTimeStr = '${invoiceDateObj.hour.toString().padLeft(2, '0')}:${invoiceDateObj.minute.toString().padLeft(2, '0')}:${invoiceDateObj.second.toString().padLeft(2, '0')} +06';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        theme: theme,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // ==========================================
              // 1. TOP HEADER & OFFICIAL TIMESTAMP
              // ==========================================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Left: Company Branding
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          fixTxt(business.businessName),
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green900,
                          ),
                        ),
                        pw.SizedBox(height: 1),
                        pw.Text(
                          fixTxt(business.tagline),
                          style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey700),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          fixTxt(isEnglish
                              ? 'Address: ${business.address} | Phone: ${business.phone}'
                              : 'ঠিকানা: ${business.address} | মোবাইল: ${business.phone}'),
                          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                        ),
                        pw.Text(
                          fixTxt(isEnglish
                              ? 'Proprietor: ${business.proprietorName}'
                              : 'প্রোপাইটর: ${business.proprietorName}'),
                          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                        ),
                      ],
                    ),
                  ),

                  // Right: Timestamp Box & Verification QR
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(
                            '$invoiceDate $invoiceTimeStr',
                            style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            isEnglish ? 'Invoice: #$invoiceNumber' : 'মেমো নং: #$invoiceNumber',
                            style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                          ),
                          pw.Text(
                            isEnglish ? 'Status: ${remainingDueVal <= 0 ? "PAID" : "UNPAID DUE"}' : 'স্ট্যাটাস: ${remainingDueVal <= 0 ? "পরিশোধিত" : "বকেয়া রয়েছে"}',
                            style: pw.TextStyle(
                              fontSize: 7.5,
                              fontWeight: pw.FontWeight.bold,
                              color: remainingDueVal <= 0 ? PdfColors.green800 : PdfColors.red800,
                            ),
                          ),
                        ],
                      ),
                      pw.SizedBox(width: 8),
                      pw.Container(
                        width: 40,
                        height: 40,
                        padding: const pw.EdgeInsets.all(2),
                        decoration: pw.BoxDecoration(
                          border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
                          borderRadius: pw.BorderRadius.circular(3),
                        ),
                        child: pw.BarcodeWidget(
                          barcode: pw.Barcode.qrCode(),
                          data: 'BB-INV:$invoiceNumber|CLIENT:$clientName|TOTAL:$grandTotalVal|DUE:$remainingDueVal',
                          width: 36,
                          height: 36,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 6),
              pw.Container(height: 1.5, color: PdfColors.green900),
              pw.SizedBox(height: 6),

              // ==========================================
              // 2. CHALAN TITLE BANNER
              // ==========================================
              pw.Center(
                child: pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 3),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.green900,
                    borderRadius: pw.BorderRadius.circular(3),
                  ),
                  child: pw.Text(
                    fixTxt(isEnglish ? 'COMMERCIAL CASH MEMO & DELIVERY CHALAN' : 'বাণিজ্যিক ক্যাশ মেমো ও ডেলিভারি চালান'),
                    style: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 9.5),
                  ),
                ),
              ),
              pw.SizedBox(height: 7),

              // ==========================================
              // 3. TWO-COLUMN CLIENT & LOGISTICS INFO BOX
              // ==========================================
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Column 1: Client & Delivery Site Info
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(7),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.grey100,
                        borderRadius: pw.BorderRadius.circular(4),
                        border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            fixTxt(isEnglish ? 'CUSTOMER & SITE INFORMATION' : 'গ্রাহক ও সাইটের বিবরণ'),
                            style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            fixTxt(isEnglish ? 'Client Name: $clientName' : 'গ্রাহকের নাম: $clientName'),
                            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            fixTxt(isEnglish ? 'Mobile: ${clientPhone.isNotEmpty ? clientPhone : "N/A"}' : 'মোবাইল: ${clientPhone.isNotEmpty ? clientPhone : "দেওয়া নেই"}'),
                            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                          ),
                          pw.Text(
                            fixTxt(isEnglish ? 'Delivery Site: ${deliverySite.isNotEmpty ? deliverySite : "Standard Site"}' : 'ডেলিভারি স্থান: ${deliverySite.isNotEmpty ? deliverySite : "সাইট সরবরাহ"}'),
                            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                          ),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 8),

                  // Column 2: Logistics & Dispatch Log
                  pw.Expanded(
                    child: pw.Container(
                      padding: const pw.EdgeInsets.all(7),
                      decoration: pw.BoxDecoration(
                        color: PdfColors.grey100,
                        borderRadius: pw.BorderRadius.circular(4),
                        border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
                      ),
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            fixTxt(isEnglish ? 'LOGISTICS & DISPATCH LOG' : 'পরিবহন ও ডেলিভারি লগ'),
                            style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            fixTxt(isEnglish ? 'Truck No: ${truckNumber.isNotEmpty ? truckNumber : "Not Specified"}' : 'গাড়ির নম্বর: ${truckNumber.isNotEmpty ? truckNumber : "নির্দিষ্ট নয়"}'),
                            style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                          ),
                          pw.SizedBox(height: 2),
                          pw.Text(
                            fixTxt(isEnglish ? 'Driver Name: ${driverName.isNotEmpty ? driverName : "On Duty"}' : 'ড্রাইভার: ${driverName.isNotEmpty ? driverName : "অন ডিউটি"}'),
                            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                          ),
                          pw.Text(
                            fixTxt(isEnglish ? 'Supply Unit: $unitType (Direct Dispatch)' : 'সরবরাহ একক: $unitType (সাইটে সরবরাহ)'),
                            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 8),

              // ==========================================
              // 4. DETAILED MATERIAL & MEASUREMENT TABLE
              // ==========================================
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.6),
                children: [
                  // Table Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.green900),
                    children: [
                      _buildTableHeaderCell(fixTxt(isEnglish ? 'Sl' : 'নং'), widthRatio: 0.08, align: pw.TextAlign.center),
                      _buildTableHeaderCell(fixTxt(isEnglish ? 'Item Description' : 'মালামালের বিবরণ'), widthRatio: 0.36),
                      _buildTableHeaderCell(fixTxt(isEnglish ? 'Dimensions (L×W×H)' : 'গাড়ির সাইজ / মাপ'), widthRatio: 0.22, align: pw.TextAlign.center),
                      _buildTableHeaderCell(fixTxt(isEnglish ? 'Trucks' : 'গাড়ি'), widthRatio: 0.10, align: pw.TextAlign.center),
                      _buildTableHeaderCell(fixTxt(isEnglish ? 'Quantity' : 'পরিমাণ'), widthRatio: 0.14, align: pw.TextAlign.center),
                      _buildTableHeaderCell(fixTxt(isEnglish ? 'Rate (৳)' : 'দর (৳)'), widthRatio: 0.12, align: pw.TextAlign.right),
                      _buildTableHeaderCell(fixTxt(isEnglish ? 'Total (৳)' : 'মোট (৳)'), widthRatio: 0.16, align: pw.TextAlign.right),
                    ],
                  ),
                  // Table Data Row
                  pw.TableRow(
                    children: [
                      _buildTableCell('১', align: pw.TextAlign.center),
                      _buildTableCell(fixTxt(itemName), isBold: true),
                      _buildTableCell(fixTxt(cftDetails.isNotEmpty ? cftDetails : '-'), align: pw.TextAlign.center, fontSize: 7.5),
                      _buildTableCell('$truckCount', align: pw.TextAlign.center),
                      _buildTableCell('${qty.toStringAsFixed(1)} $unitType', align: pw.TextAlign.center),
                      _buildTableCell(rate.toStringAsFixed(2), align: pw.TextAlign.right),
                      _buildTableCell(itemsTotal.toStringAsFixed(2), align: pw.TextAlign.right, isBold: true),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 7),

              // ==========================================
              // 5. SIDE-BY-SIDE BILLING & PAYMENT TABLES (EXACT IMAGE CONCEPT)
              // ==========================================
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  // Table 1: টাকা জমার বিবরণ (Billing Breakdown)
                  pw.Expanded(
                    child: pw.Container(
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
                      ),
                      child: pw.Column(
                        children: [
                          pw.Container(
                            width: double.infinity,
                            padding: const pw.EdgeInsets.symmetric(vertical: 3),
                            color: PdfColors.grey300,
                            child: pw.Text(
                              fixTxt(isEnglish ? 'BILLING BREAKDOWN' : 'টাকা জমার বিবরণ'),
                              textAlign: pw.TextAlign.center,
                              style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                            ),
                          ),
                          _buildDualTableRow(fixTxt(isEnglish ? 'Materials Total' : 'মালামালের মূল্য'), '৳ ${itemsTotal.toStringAsFixed(0)}'),
                          if (totalTransport > 0)
                            _buildDualTableRow(fixTxt(isEnglish ? 'Carriage / Transport' : 'গাড়িভাড়া / পরিবহন'), '৳ ${totalTransport.toStringAsFixed(0)}'),
                          if (unloading > 0)
                            _buildDualTableRow(fixTxt(isEnglish ? 'Unloading / Labour' : 'খালাস / লেবার খরচ'), '৳ ${unloading.toStringAsFixed(0)}'),
                          _buildDualTableRow(fixTxt(isEnglish ? 'Subtotal Amount' : 'উপ-মোট বিল'), '৳ ${subTotalVal.toStringAsFixed(0)}'),
                          if (discount > 0)
                            _buildDualTableRow(fixTxt(isEnglish ? 'Discount Deduction' : 'বিশেষ ছাড়'), '-৳ ${discount.toStringAsFixed(0)}', isGreen: true),
                          pw.Container(
                            color: PdfColors.grey200,
                            padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                            child: pw.Row(
                              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                              children: [
                                pw.Text(
                                  fixTxt(isEnglish ? 'GRAND TOTAL BILL' : 'সর্বমোট প্রদেয় বিল'),
                                  style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                                ),
                                pw.Text(
                                  '৳ ${grandTotalVal.toStringAsFixed(0)}',
                                  style: pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  pw.SizedBox(width: 8),

                  // Table 2: টাকা পরিশোধের তথ্য (Payment Info) with Diagonal Watermark Stamp
                  pw.Expanded(
                    child: pw.Stack(
                      alignment: pw.Alignment.center,
                      children: [
                        pw.Container(
                          decoration: pw.BoxDecoration(
                            border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
                          ),
                          child: pw.Column(
                            children: [
                              pw.Container(
                                width: double.infinity,
                                padding: const pw.EdgeInsets.symmetric(vertical: 3),
                                color: PdfColors.grey300,
                                child: pw.Text(
                                  fixTxt(isEnglish ? 'PAYMENT SETTLEMENT INFO' : 'টাকা পরিশোধের তথ্য'),
                                  textAlign: pw.TextAlign.center,
                                  style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
                                ),
                              ),
                              _buildDualTableRow(fixTxt(isEnglish ? 'Channel' : 'মাধ্যম'), fixTxt(paymentMethod)),
                              _buildDualTableRow(fixTxt(isEnglish ? 'Mode' : 'পদ্ধতি'), fixTxt(isEnglish ? 'Official Memo' : 'নগদ / চালান')),
                              _buildDualTableRow(fixTxt(isEnglish ? 'Ref No' : 'সংগ্রহ নম্বর'), '#$invoiceNumber'),
                              _buildDualTableRow(fixTxt(isEnglish ? 'Date' : 'জমার তারিখ'), invoiceDate),
                              _buildDualTableRow(fixTxt(isEnglish ? 'Amount Paid' : 'পরিশোধিত নগদ'), '৳ ${paid.toStringAsFixed(0)}', isGreen: true),
                              pw.Container(
                                color: remainingDueVal > 0 ? PdfColors.red50 : PdfColors.green50,
                                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                                child: pw.Row(
                                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                  children: [
                                    pw.Text(
                                      fixTxt(isEnglish ? 'NET DUE BALANCE' : 'অবশিষ্ট বাজার বকেয়া'),
                                      style: pw.TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: pw.FontWeight.bold,
                                        color: remainingDueVal > 0 ? PdfColors.red900 : PdfColors.green900,
                                      ),
                                    ),
                                    pw.Text(
                                      '৳ ${remainingDueVal.toStringAsFixed(0)}',
                                      style: pw.TextStyle(
                                        fontSize: 8.5,
                                        fontWeight: pw.FontWeight.bold,
                                        color: remainingDueVal > 0 ? PdfColors.red900 : PdfColors.green900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Prominent Watermark Stamp (PAID in Red/Green border or DUE in Red)
                        pw.Transform.rotate(
                          angle: -0.26,
                          child: pw.Container(
                            padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                            decoration: pw.BoxDecoration(
                              border: pw.Border.all(
                                color: remainingDueVal <= 0 ? PdfColors.green800 : PdfColors.red800,
                                width: 2,
                              ),
                              borderRadius: pw.BorderRadius.circular(4),
                            ),
                            child: pw.Text(
                              remainingDueVal <= 0
                                  ? (isEnglish ? 'PAID' : 'PAID')
                                  : (isEnglish ? 'DUE' : 'DUE'),
                              style: pw.TextStyle(
                                fontSize: 18,
                                fontWeight: pw.FontWeight.bold,
                                color: remainingDueVal <= 0 ? PdfColors.green800 : PdfColors.red800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 6),

              // ==========================================
              // 6. IN-WORDS LINE (ঠিক ছবির মতো "এক হাজার দুই শত টাকা মাত্র")
              // ==========================================
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(3),
                  border: pw.Border.all(color: PdfColors.grey300, width: 0.6),
                ),
                child: pw.Row(
                  children: [
                    pw.Text(
                      fixTxt(isEnglish ? 'Amount in Words: ' : 'কথায়: '),
                      style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800),
                    ),
                    pw.Expanded(
                      child: pw.Text(
                        fixTxt(isEnglish
                            ? NumberToWordsHelper.toEnglishWords(grandTotalVal)
                            : NumberToWordsHelper.toBanglaWords(grandTotalVal)),
                        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: PdfColors.green900),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 6),

              // ==========================================
              // 7. OFFICIAL DECLARATION (প্রত্যয়নপত্র)
              // ==========================================
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: pw.BoxDecoration(
                  color: PdfColors.green50,
                  borderRadius: pw.BorderRadius.circular(3),
                  border: pw.Border.all(color: PdfColors.green700, width: 0.5),
                ),
                child: pw.Text(
                  fixTxt(isEnglish
                      ? 'Confirmation: It is certified that the construction materials specified above have been dispatched and delivered to the destination site in accurate measurement and agreed commercial quality.'
                      : 'প্রত্যয়ন: প্রত্যয়ন করা যাচ্ছে যে উপরিউক্ত গ্রাহক/কোম্পানি $clientName এর অনুকূলে উল্লেখিত নির্মাণ সামগ্রী সঠিক পরিমাপে ও মানে ডেলিভারি সম্পন্ন হয়েছে।'),
                  style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey900),
                ),
              ),
              pw.SizedBox(height: 6),

              // ==========================================
              // 8. SPECIAL INSTRUCTIONS BOX (বিশেষ নির্দেশাবলী)
              // ==========================================
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
                  borderRadius: pw.BorderRadius.circular(3),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      fixTxt(isEnglish ? 'SPECIAL TERMS & CONDITIONS:' : 'বিশেষ নির্দেশাবলী:'),
                      style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      fixTxt(isEnglish
                          ? '1. Inspect and verify truck body dimensions (L×W×H) and material quality before unloading at site.\n2. No dispute regarding quantity or material grade will be entertained once goods are discharged.\n3. Outstanding due balance is strictly payable within 7 business days from the memo date.\n4. Cheque or online bank payments are subject to actual bank clearance and realization.'
                          : '১. মালামাল সাইটে আনলোডের পূর্বেই দৈর্ঘ্য, প্রস্থ, উচ্চতা মেপে পরিমাপ ও মান যাচাই করে বুঝে নিন।\n২. একবার মালামাল আনলোড হওয়ার পর কোনো পরিমাপ বা মান সংক্রান্ত আপত্তি গ্রহণযোগ্য হবে না।\n৩. বকেয়া পাওনা মেমো ইস্যুর তারিখ হতে আগামী ৭ কার্যদিবসের মধ্যে পরিশোধযোগ্য।\n৪. চেক বা ব্যাংক পেমেন্ট অনুমোদনের পরেই কেবল হিসাবের চূড়ান্ত নিষ্পত্তি গণ্য হবে।'),
                      style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey800, lineSpacing: 1.2),
                    ),
                  ],
                ),
              ),
              pw.Spacer(),

              // ==========================================
              // 9. THREE FORMAL SIGNATURES
              // ==========================================
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Container(width: 120, height: 0.8, color: PdfColors.grey700),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        fixTxt(isEnglish ? "Receiver's Signature" : 'মালামাল গ্রহণকারীর স্বাক্ষর'),
                        style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey800),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 120, height: 0.8, color: PdfColors.grey700),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        fixTxt(isEnglish ? "Driver's Signature" : 'ট্রাক ড্রাইভারের স্বাক্ষর'),
                        style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey800),
                      ),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Container(width: 130, height: 0.8, color: PdfColors.grey700),
                      pw.SizedBox(height: 3),
                      pw.Text(
                        fixTxt(isEnglish ? 'Authorized Signatory & Seal' : 'স্বত্বাধিকারীর স্বাক্ষর ও সীল'),
                        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800),
                      ),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 6),

              // ==========================================
              // 10. COMPUTER GENERATED FOOTER
              // ==========================================
              pw.Center(
                child: pw.Text(
                  isEnglish
                      ? 'Official Computer Generated Commercial Delivery Chalan · Powered by BusinessBro ERP'
                      : 'অফিসিয়াল কম্পিউটার জেনারেটেড বাণিজ্যিক ডেলিভারি চালান ও মেমো · Powered by BusinessBro ERP',
                  style: const pw.TextStyle(fontSize: 6.5, color: PdfColors.grey500),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildTableHeaderCell(String text, {double widthRatio = 0.2, pw.TextAlign align = pw.TextAlign.start}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(fontSize: 7.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
      ),
    );
  }

  pw.Widget _buildTableCell(String text, {pw.TextAlign align = pw.TextAlign.start, bool isBold = false, double fontSize = 8}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: pw.Text(
        text,
        textAlign: align,
        style: pw.TextStyle(
          fontSize: fontSize,
          fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: PdfColors.black,
        ),
      ),
    );
  }

  pw.Widget _buildDualTableRow(String label, String value, {bool isGreen = false}) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.4)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 7.5, color: PdfColors.grey800),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 7.5,
              fontWeight: pw.FontWeight.bold,
              color: isGreen ? PdfColors.green800 : PdfColors.black,
            ),
          ),
        ],
      ),
    );
  }

  void resetForm() {
    selectedClientId = null;
    clientNameController.clear();
    clientPhoneController.clear();
    deliverySiteController.clear();
    truckNumberController.clear();
    driverNameController.clear();
    itemNameController.clear();
    rateController.clear();
    quantityController.clear();
    truckCountController.text = '1';
    perTruckFareController.clear();
    unloadingCostController.clear();
    discountAmountController.clear();
    paidAmountController.clear();
    materialsTotal.value = 0.0;
    transportTotal.value = 0.0;
    subTotal.value = 0.0;
    grandTotal.value = 0.0;
    remainingDue.value = 0.0;
    clientPreviousDue.value = 0.0;
    cftMeasurementDetails = '';
    _singleTruckCft = 0.0;
    currentInvoiceId = '';
  }

  @override
  void onClose() {
    clientNameController.dispose();
    clientPhoneController.dispose();
    deliverySiteController.dispose();
    truckNumberController.dispose();
    driverNameController.dispose();
    itemNameController.dispose();
    rateController.dispose();
    quantityController.dispose();
    truckCountController.dispose();
    perTruckFareController.dispose();
    unloadingCostController.dispose();
    discountAmountController.dispose();
    paidAmountController.dispose();
    super.onClose();
  }
}
