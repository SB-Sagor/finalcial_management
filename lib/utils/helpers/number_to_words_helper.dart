class NumberToWordsHelper {
  NumberToWordsHelper._();

  static const List<String> _bnUnits = [
    '',
    'এক',
    'দুই',
    'তিন',
    'চার',
    'পাঁচ',
    'ছয়',
    'সাত',
    'আট',
    'নয়',
    'দশ',
    'এগারো',
    'বারো',
    'তেরো',
    'চৌদ্দ',
    'পনেরো',
    'ষোলো',
    'সতেরো',
    'আঠারো',
    'উনিশ',
    'বিশ',
    'একুশ',
    'বাইশ',
    'তেইশ',
    'চব্বিশ',
    'পঁচিশ',
    'ছাব্বিশ',
    'সাতাশ',
    'আটাশ',
    'ঊনত্রিশ',
    'ত্রিশ',
    'একত্রিশ',
    'বত্রিশ',
    'তেত্রিশ',
    'চৌত্রিশ',
    'পঁয়ত্রিশ',
    'ছত্রিশ',
    'সাঁইত্রিশ',
    'আটত্রিশ',
    'ঊনচল্লিশ',
    'চল্লিশ',
    'একচল্লিশ',
    'বিয়াল্লিশ',
    'তেতাল্লিশ',
    'চুয়াল্লিশ',
    'পঁয়তাল্লিশ',
    'ছেচল্লিশ',
    'সাতচল্লিশ',
    'আটচল্লিশ',
    'ঊনপঞ্চাশ',
    'পঞ্চাশ',
    'একান্ন',
    'বায়ান্ন',
    'তিপ্পান্ন',
    'চুয়ান্ন',
    'পঞ্চান্ন',
    'ছাপ্পান্ন',
    'সাতান্ন',
    'আটান্ন',
    'ঊনষাট',
    'ষাট',
    'একষট্টি',
    'বাষট্টি',
    'তেষট্টি',
    'চৌষট্টি',
    'পঁয়ষট্টি',
    'ছেষট্টি',
    'সাতষট্টি',
    'আটষট্টি',
    'ঊনসত্তর',
    'সত্তর',
    'একাত্তর',
    'বাহাত্তর',
    'তিয়াত্তর',
    'চুয়াত্তর',
    'পঁচাত্তর',
    'ছিয়াত্তর',
    'সাতাত্তর',
    'আটাত্তর',
    'ঊনআশি',
    'আশি',
    'একাশি',
    'বিরাশি',
    'তিরাশি',
    'চুরাশি',
    'পঁচাশি',
    'ছিয়াশি',
    'সাতাশি',
    'অষ্টআশি',
    'ঊননব্বই',
    'নব্বই',
    'একানব্বই',
    'বিরানব্বই',
    'তিরানব্বই',
    'চুরানব্বই',
    'পঁচানব্বই',
    'ছিয়ানব্বই',
    'সাতানব্বই',
    'আটানব্বই',
    'নিরানব্বই',
  ];

  static const List<String> _enUnits = [
    '',
    'One',
    'Two',
    'Three',
    'Four',
    'Five',
    'Six',
    'Seven',
    'Eight',
    'Nine',
    'Ten',
    'Eleven',
    'Twelve',
    'Thirteen',
    'Fourteen',
    'Fifteen',
    'Sixteen',
    'Seventeen',
    'Eighteen',
    'Nineteen',
  ];

  static const List<String> _enTens = [
    '',
    '',
    'Twenty',
    'Thirty',
    'Forty',
    'Fifty',
    'Sixty',
    'Seventy',
    'Eighty',
    'Ninety',
  ];

  /// Converts a numeric amount to Bengali words (e.g. 125000 -> এক লক্ষ পঁচিশ হাজার টাকা মাত্র)
  static String toBanglaWords(num amount) {
    int n = amount.toInt();
    if (n == 0) return 'শূন্য টাকা মাত্র';

    final StringBuffer buffer = StringBuffer();

    if (n >= 10000000) {
      final crore = n ~/ 10000000;
      buffer.write(
        '${toBanglaWords(crore).replaceAll(' টাকা মাত্র', '')} কোটি ',
      );
      n %= 10000000;
    }

    if (n >= 100000) {
      final lakh = n ~/ 100000;
      buffer.write('${_bnUnits[lakh]} লক্ষ ');
      n %= 100000;
    }

    if (n >= 1000) {
      final thousand = n ~/ 1000;
      buffer.write('${_bnUnits[thousand]} হাজার ');
      n %= 1000;
    }

    if (n >= 100) {
      final hundred = n ~/ 100;
      buffer.write('${_bnUnits[hundred]} শত ');
      n %= 100;
    }

    if (n > 0) {
      buffer.write('${_bnUnits[n]} ');
    }

    buffer.write('টাকা মাত্র');
    return buffer.toString().trim();
  }

  /// Converts a numeric amount to English words (e.g. 125000 -> One Lakh Twenty Five Thousand Taka Only)
  static String toEnglishWords(num amount) {
    int n = amount.toInt();
    if (n == 0) return 'Zero Taka Only';

    final StringBuffer buffer = StringBuffer();

    if (n >= 10000000) {
      final crore = n ~/ 10000000;
      buffer.write(
        '${toEnglishWords(crore).replaceAll(' Taka Only', '')} Crore ',
      );
      n %= 10000000;
    }

    if (n >= 100000) {
      final lakh = n ~/ 100000;
      buffer.write('${_convertUnderHundred(lakh)} Lakh ');
      n %= 100000;
    }

    if (n >= 1000) {
      final thousand = n ~/ 1000;
      buffer.write('${_convertUnderHundred(thousand)} Thousand ');
      n %= 1000;
    }

    if (n >= 100) {
      final hundred = n ~/ 100;
      buffer.write('${_enUnits[hundred]} Hundred ');
      n %= 100;
    }

    if (n > 0) {
      buffer.write('${_convertUnderHundred(n)} ');
    }

    buffer.write('Taka Only');
    return buffer.toString().trim();
  }

  static String _convertUnderHundred(int n) {
    if (n < 20) return _enUnits[n];
    final ten = n ~/ 10;
    final unit = n % 10;
    return '${_enTens[ten]}${unit > 0 ? " ${_enUnits[unit]}" : ""}';
  }
}
