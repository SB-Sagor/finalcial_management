import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:finalcial_management/data/services/storage_service.dart';

class WhatsAppHelper {
  WhatsAppHelper._();

  /// Cleans and formats phone number for WhatsApp wa.me link (e.g., 01711... -> 8801711...)
  static String formatPhoneForWhatsApp(String rawPhone) {
    String clean = rawPhone.replaceAll(RegExp(r'[^\d]'), '');
    if (clean.startsWith('880')) return clean;
    if (clean.startsWith('01')) return '88$clean';
    return clean;
  }

  /// Sends a polite Bengali payment reminder to client's WhatsApp
  static Future<void> sendDueReminder({
    required String phone,
    required String clientName,
    required double dueAmount,
    required String projectOrRole,
  }) async {
    final business = StorageService.instance.getBusinessProfile();
    final formattedPhone = formatPhoneForWhatsApp(phone);

    final StringBuffer msg = StringBuffer();
    msg.writeln("আসসালামু আলাইকুম $clientName ছাহেব,");
    if (projectOrRole.isNotEmpty && projectOrRole != 'হিসাব') {
      msg.writeln(
        "আপনার \"$projectOrRole\" বাবদ সর্বমোট বকেয়া পাওনা: *৳${dueAmount.toStringAsFixed(0)}*।",
      );
    } else {
      msg.writeln(
        "আপনার নিকট আমাদের সর্বমোট বকেয়া পাওনা: *৳${dueAmount.toStringAsFixed(0)}*।",
      );
    }
    msg.writeln(
      "অনুগ্রহ করে নিচের যেকোনো মাধ্যমে বকেয়া টাকা পরিশোধের অনুরোধ জানাচ্ছি:\n",
    );

    bool hasAccount = false;
    if (business.bkashNumber.trim().isNotEmpty) {
      msg.writeln("📱 *বিকাশ (bKash):* ${business.bkashNumber.trim()}");
      hasAccount = true;
    }
    if (business.nagadNumber.trim().isNotEmpty) {
      msg.writeln("📱 *নগদ (Nagad):* ${business.nagadNumber.trim()}");
      hasAccount = true;
    }
    if (business.bankDetails.trim().isNotEmpty) {
      msg.writeln("🏦 *ব্যাংক হিসাব:* ${business.bankDetails.trim()}");
      hasAccount = true;
    }
    if (!hasAccount) {
      msg.writeln("📞 *যোগাযোগের নম্বর:* ${business.phone}");
    }
    msg.writeln(
      "\nটাকা পরিশোধের পর আমাদের কল বা মেসেজ দিয়ে কনফার্ম করার অনুরোধ রইল। ধন্যবাদ।\n",
    );
    msg.writeln("ধন্যবাদান্তে,");
    msg.writeln("*${business.businessName}*");
    if (business.proprietorName.isNotEmpty) {
      msg.writeln("প্রোপাইটর: ${business.proprietorName}");
    }
    msg.writeln("মোবাইল: ${business.phone}");

    if (formattedPhone.length < 10) {
      Get.snackbar(
        'সতর্কবার্তা',
        'সঠিক মোবাইল নাম্বার পাওয়া যায়নি। দয়া করে কাস্টমারের ফোন নাম্বার চেক করুন।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    await _launchWhatsAppOrCopy(formattedPhone, msg.toString());
  }

  /// Sends a detailed Bengali or English invoice memo summary to client's WhatsApp
  static Future<void> sendInvoiceMemo({
    required String phone,
    required String clientName,
    required String invoiceNumber,
    required String itemName,
    required double quantity,
    required double rate,
    required int truckCount,
    required double transportFare,
    required double grandTotal,
    required double paidAmount,
    required double dueAmount,
    String unitType = 'CFT',
    String deliverySite = '',
    String truckNumber = '',
    String driverName = '',
    double unloadingCost = 0.0,
    double discountAmount = 0.0,
    String memoLanguage = 'bn',
  }) async {
    final business = StorageService.instance.getBusinessProfile();
    final formattedPhone = formatPhoneForWhatsApp(phone);
    final isEnglish = memoLanguage == 'en';

    final StringBuffer msg = StringBuffer();

    if (isEnglish) {
      msg.writeln("🧾 *INVOICE / DELIVERY CHALAN - ${business.businessName}*");
      msg.writeln();
      msg.writeln("Invoice No: #$invoiceNumber");
      msg.writeln(
        "Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
      );
      msg.writeln("Bill To: $clientName");
      if (phone.isNotEmpty) msg.writeln("Phone: $phone");
      if (deliverySite.isNotEmpty) msg.writeln("Delivery Site: $deliverySite");
      if (truckNumber.isNotEmpty) msg.writeln("Truck No: $truckNumber");
      if (driverName.isNotEmpty) msg.writeln("Driver: $driverName");
      msg.writeln("--------------------------------");
      msg.writeln("Item Description: $itemName");
      msg.writeln(
        "Quantity: ${quantity.toStringAsFixed(1)} $unitType ($truckCount Truck${truckCount > 1 ? "s" : ""})",
      );
      msg.writeln("Rate: ৳${rate.toStringAsFixed(0)} / $unitType");
      msg.writeln("Material Amount: ৳${(rate * quantity).toStringAsFixed(0)}");
      if (transportFare > 0) {
        msg.writeln("Carriage / Fare: ৳${transportFare.toStringAsFixed(0)}");
      }
      if (unloadingCost > 0) {
        msg.writeln("Unloading / Labour: ৳${unloadingCost.toStringAsFixed(0)}");
      }
      if (discountAmount > 0) {
        msg.writeln("Discount: -৳${discountAmount.toStringAsFixed(0)}");
      }
      msg.writeln("--------------------------------");
      msg.writeln("Grand Total: ৳${grandTotal.toStringAsFixed(0)}");
      msg.writeln("Paid Amount: ৳${paidAmount.toStringAsFixed(0)}");
      msg.writeln("Remaining Due: ৳${dueAmount.toStringAsFixed(0)}");
      msg.writeln("--------------------------------");
      msg.writeln("Thank you for doing business with us!");
      msg.writeln();
      msg.writeln("Proprietor: ${business.proprietorName}");
      msg.writeln("Mobile: ${business.phone}");
      if (business.address.isNotEmpty) {
        msg.writeln("Address: ${business.address}");
      }
    } else {
      msg.writeln("🧾 *চালান ও ক্যাশ মেমো - ${business.businessName}*");
      msg.writeln();
      msg.writeln("চালান নং: #$invoiceNumber");
      msg.writeln(
        "তারিখ: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
      );
      msg.writeln("সম্মানিত গ্রাহক: $clientName");
      if (phone.isNotEmpty) msg.writeln("মোবাইল: $phone");
      if (deliverySite.isNotEmpty) msg.writeln("ডেলিভারি স্থান: $deliverySite");
      if (truckNumber.isNotEmpty) msg.writeln("গাড়ির নম্বর: $truckNumber");
      if (driverName.isNotEmpty) msg.writeln("ড্রাইভার: $driverName");
      msg.writeln("--------------------------------");
      msg.writeln("পণ্যের বিবরণ: $itemName");
      msg.writeln(
        "পরিমাণ: ${quantity.toStringAsFixed(1)} $unitType ($truckCount গাড়ি)",
      );
      msg.writeln("দর (Rate): ৳${rate.toStringAsFixed(0)} / $unitType");
      msg.writeln("মালের দাম: ৳${(rate * quantity).toStringAsFixed(0)}");
      if (transportFare > 0) {
        msg.writeln("গাড়িভাড়া / পরিবহন: ৳${transportFare.toStringAsFixed(0)}");
      }
      if (unloadingCost > 0) {
        msg.writeln(
          "আনলোডিং / লেবার খরচ: ৳${unloadingCost.toStringAsFixed(0)}",
        );
      }
      if (discountAmount > 0) {
        msg.writeln("ছাড় / ডিসকাউন্ট: -৳${discountAmount.toStringAsFixed(0)}");
      }
      msg.writeln("--------------------------------");
      msg.writeln("সর্বমোট বিল: ৳${grandTotal.toStringAsFixed(0)}");
      msg.writeln("পরিশোধ (নগদ জমা): ৳${paidAmount.toStringAsFixed(0)}");
      msg.writeln("অবশিষ্ট বকেয়া: ৳${dueAmount.toStringAsFixed(0)}");
      msg.writeln("--------------------------------");
      msg.writeln("ব্যবসায়ের সাথে থাকার জন্য আন্তরিক ধন্যবাদ।");
      msg.writeln();
      msg.writeln("প্রোপাইটর: ${business.proprietorName}");
      msg.writeln("মোবাইল: ${business.phone}");
      if (business.address.isNotEmpty) {
        msg.writeln("ঠিকানা: ${business.address}");
      }
    }

    final message = msg.toString();

    if (formattedPhone.length < 10) {
      // Prompt user to enter phone or copy to clipboard
      await Clipboard.setData(ClipboardData(text: message));
      Get.snackbar(
        isEnglish ? 'Copied to Clipboard' : 'ক্লিপবোর্ডে কপি হয়েছে',
        isEnglish
            ? 'Customer phone number missing. The invoice memo text has been copied to clipboard.'
            : 'কাস্টমারের ফোন নাম্বার পাওয়া যায়নি। বিল মেমোটি ক্লিপবোর্ডে কপি করা হয়েছে।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blueGrey,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
      return;
    }

    await _launchWhatsAppOrCopy(formattedPhone, message);
  }

  static Future<void> _launchWhatsAppOrCopy(
    String formattedPhone,
    String message,
  ) async {
    final urlString =
        'https://wa.me/$formattedPhone?text=${Uri.encodeComponent(message)}';
    final Uri uri = Uri.parse(urlString);

    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await Clipboard.setData(ClipboardData(text: message));
        Get.snackbar(
          'মেসেজ কপি করা হয়েছে',
          'WhatsApp ওপেন করা যায়নি। মেমোটি ক্লিপবোর্ডে কপি করা হয়েছে।',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blueGrey,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: message));
      Get.snackbar(
        'মেসেজ কপি করা হয়েছে',
        'মেমোটি ক্লিপবোর্ডে কপি করা হয়েছে।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blueGrey,
        colorText: Colors.white,
      );
    }
  }

  /// Opens direct WhatsApp chat with a contact (Native WhatsApp Integration)
  static Future<void> openWhatsAppChat(
    String rawPhone, {
    String? defaultMessage,
  }) async {
    final formattedPhone = formatPhoneForWhatsApp(rawPhone);
    if (formattedPhone.length < 10) {
      Get.snackbar(
        'সতর্কবার্তা',
        'সঠিক মোবাইল নাম্বার পাওয়া যায়নি। কন্টাক্টের ফোন নাম্বার চেক করুন।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    final queryParam = defaultMessage != null && defaultMessage.isNotEmpty
        ? '?text=${Uri.encodeComponent(defaultMessage)}'
        : '';
    final Uri uri = Uri.parse('https://wa.me/$formattedPhone$queryParam');

    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        Get.snackbar(
          'WhatsApp ওপেন করা যায়নি',
          'আপনার ডিভাইসে WhatsApp ইন্সটল করা আছে কিনা তা নিশ্চিত করুন।',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.blueGrey,
          colorText: Colors.white,
        );
      }
    } catch (_) {
      Get.snackbar(
        'ত্রুটি',
        'WhatsApp লিংক ওপেন করা সম্ভব হয়নি।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blueGrey,
        colorText: Colors.white,
      );
    }
  }

  /// Sends a formatted account statement summary to client via WhatsApp
  static Future<void> sendStatementSummary({
    required String phone,
    required String clientName,
    required double totalBilled,
    required double totalPaid,
    required double netDue,
    required List<Map<String, dynamic>> recentEntries,
    String language = 'bn',
  }) async {
    final business = StorageService.instance.getBusinessProfile();
    final isEnglish = language == 'en';
    final formattedPhone = formatPhoneForWhatsApp(phone);

    final StringBuffer msg = StringBuffer();

    if (isEnglish) {
      msg.writeln("📊 *ACCOUNT STATEMENT - ${business.businessName}*");
      msg.writeln(
        "Statement Date: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
      );
      msg.writeln("Account: $clientName");
      msg.writeln("--------------------------------");
      msg.writeln(
        "Total Invoiced / Debits: ৳${totalBilled.toStringAsFixed(0)}",
      );
      msg.writeln("Total Paid / Credits: ৳${totalPaid.toStringAsFixed(0)}");
      msg.writeln("*Net Balance Due: ৳${netDue.toStringAsFixed(0)}*");
      msg.writeln("--------------------------------");
      if (recentEntries.isNotEmpty) {
        msg.writeln("Recent Ledger Entries:");
        final top = recentEntries.take(5).toList();
        for (var e in top) {
          final title = e['title'] ?? '';
          final amt = e['amount'] ?? 0;
          final status = e['status'] == 'paid' ? '(CR/Paid)' : '(DR/Bill)';
          msg.writeln("• $title: ৳$amt $status");
        }
        msg.writeln("--------------------------------");
      }
      msg.writeln("Proprietor: ${business.proprietorName} (${business.phone})");
    } else {
      msg.writeln(
        "📊 *হিসাবের বিবরণী / লেজার স্টেটমেন্ট — ${business.businessName}*",
      );
      msg.writeln(
        "তারিখ: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
      );
      msg.writeln("গ্রাহক: $clientName");
      msg.writeln("--------------------------------");
      msg.writeln("মোট চালানের মূল্য: ৳${totalBilled.toStringAsFixed(0)}");
      msg.writeln("মোট পরিশোধ / জমা: ৳${totalPaid.toStringAsFixed(0)}");
      msg.writeln("*বর্তমান অবশিষ্ট বকেয়া: ৳${netDue.toStringAsFixed(0)}*");
      msg.writeln("--------------------------------");
      if (recentEntries.isNotEmpty) {
        msg.writeln("সাম্প্রতিক লেনদেনের বিবরণ:");
        final top = recentEntries.take(5).toList();
        for (var e in top) {
          final title = e['title'] ?? '';
          final amt = e['amount'] ?? 0;
          final status = e['status'] == 'paid' ? '(জমা)' : '(বিল)';
          msg.writeln("• $title: ৳$amt $status");
        }
        msg.writeln("--------------------------------");
      }
      msg.writeln("প্রোপাইটর: ${business.proprietorName} (${business.phone})");
    }

    if (formattedPhone.length < 10) {
      await Clipboard.setData(ClipboardData(text: msg.toString()));
      Get.snackbar(
        'ক্লিপবোর্ডে কপি হয়েছে',
        'কাস্টমারের মোবাইল নাম্বার পাওয়া যায়নি। স্টেটমেন্টটি ক্লিপবোর্ডে কপি করা হয়েছে।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.blueGrey,
        colorText: Colors.white,
      );
      return;
    }

    await _launchWhatsAppOrCopy(formattedPhone, msg.toString());
  }

  /// Initiates a native phone dialer call
  static Future<void> makePhoneCall(String rawPhone) async {
    final cleanPhone = rawPhone.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleanPhone.isEmpty) {
      Get.snackbar(
        'সতর্কবার্তা',
        'কোনো ফোন নাম্বার দেওয়া নেই।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    final Uri uri = Uri.parse('tel:$cleanPhone');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    } catch (_) {
      Get.snackbar(
        'ত্রুটি',
        'কল ডায়াল করা যায়নি।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }
}
