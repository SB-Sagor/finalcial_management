import 'package:flutter_test/flutter_test.dart';
import 'package:finalcial_management/utils/helpers/number_to_words_helper.dart';
import 'package:finalcial_management/utils/helpers/safe_bangla_shaper.dart';
import 'package:finalcial_management/utils/helpers/memo_html_helper.dart';
import 'package:finalcial_management/data/models/invoice_model.dart';
import 'package:finalcial_management/data/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    Get.put(StorageService());
    await StorageService.instance.init();
  });

  test('NumberToWordsHelper generates accurate Bangla words', () {
    expect(NumberToWordsHelper.toBanglaWords(1200), contains('এক হাজার দুই শত টাকা মাত্র'));
    expect(NumberToWordsHelper.toEnglishWords(1200), contains('One Thousand Two Hundred Taka Only'));
  });

  test('SafeBanglaShaper safely shapes Bengali without RangeError', () {
    final words = [
      'ভর্তির প্রাথমিক আবেদন ফি',
      'অনলাইন সার্ভিস চার্জ',
      'ব্যাংক/অনলাইন পেমেন্ট চার্জ',
      'টাকা জমার বিবরণ',
      'টাকা পরিশোধের তথ্য',
      'প্রত্যয়ন করা যাচ্ছে যে উপরিউক্ত শিক্ষার্থী Md. Rabbi Saim',
    ];

    for (final word in words) {
      final res = SafeBanglaShaper.safeEncodeAnsi(word);
      expect(res, isNotEmpty);
    }
  });

  test('MemoHtmlHelper builds complete HTML document', () {
    final invoice = InvoiceModel(
      id: 'INV-2026-001',
      clientName: 'Md. Rabbi Saim',
      clientPhone: '01711000000',
      deliverySite: 'ঢাকা উত্তরা সেক্টর ৪',
      itemName: 'সিলেট লাল বালু',
      rate: 45.0,
      quantity: 1200.0,
      truckCount: 2,
      perTruckFare: 3500.0,
      unloadingCost: 1500.0,
      discountAmount: 500.0,
      paidAmount: 50000.0,
      paymentMethod: 'Cash',
      date: DateTime(2026, 11, 13, 16, 0),
    );

    final html = MemoHtmlHelper.buildInvoiceHtml(invoice: invoice);
    expect(html, contains('<!DOCTYPE html>'));
    expect(html, contains('Md. Rabbi Saim'));
    expect(html, contains('চলতি চালানের খরচের বিবরণ'));
    expect(html, contains('খাতার জের ও মোট পাওনা'));
    expect(html, contains('বকেয়া পরিশোধের একাউন্ট বিবরণী'));
    expect(html, contains('সর্বমোট প্রদেয় পাওনা'));
  });
}
