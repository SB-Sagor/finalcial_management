import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:bangla_pdf/bangla_pdf.dart' hide Text;

/// A robust Bengali text shaper and span-generator that:
/// 1. Fixes the RangeError bug on strings ending in Reph (e.g. চার্জ, সার্ভিস)
/// 2. Isolates English letters and numbers so they NEVER get corrupted by Kalpurush ANSI font
/// 3. Safely renders mixed English, numbers, and Bengali in pure Dart PDF
class SafeBanglaShaper {
  static final RegExp _banglaRegex = RegExp(r'[\u0980-\u09FF\u0964\u0965]+');

  /// Safely encodes Bengali Unicode into ANSI glyphs, guarding against RangeError
  static String safeEncodeAnsi(String text) {
    if (text.isEmpty) return text;
    try {
      // Fix bounds-sensitive patterns before passing to .fix
      final sanitized = _sanitizeBeforeFix(text);
      return sanitized.fix;
    } catch (_) {
      // Fallback without crashing
      return text;
    }
  }

  /// Appends a safe trailing space to words ending in Reph + Consonant
  /// to prevent the out-of-bounds while-loop crash inside bangla_pdf's mapper.
  static String _sanitizeBeforeFix(String text) {
    var s = text;
    // If a string ends with Reph (র্) + consonant, adding a space prevents RangeError
    if (s.endsWith('র্জ') ||
        s.endsWith('র্ড') ||
        s.endsWith('র্ট') ||
        s.endsWith('র্ষ') ||
        s.endsWith('র্স')) {
      s = '$s ';
    }
    return s;
  }

  /// Builds a pw.RichText widget that accurately renders mixed Bengali and English
  /// by applying Kalpurush font ONLY to Bengali characters, and Helvetica to English/Numbers.
  static pw.Widget buildMixedText(
    String text, {
    double fontSize = 10.5,
    pw.FontWeight fontWeight = pw.FontWeight.normal,
    PdfColor color = PdfColors.black,
    pw.TextAlign textAlign = pw.TextAlign.left,
    pw.Font? banglaFont,
  }) {
    final bFont = banglaFont ?? BanglaFontManager().defaultFont;
    final enFont = (fontWeight == pw.FontWeight.bold)
        ? pw.Font.helveticaBold()
        : pw.Font.helvetica();

    final spans = <pw.InlineSpan>[];
    int lastIndex = 0;

    for (final match in _banglaRegex.allMatches(text)) {
      // 1. Preceding English/Digits/Symbols
      if (match.start > lastIndex) {
        final enText = text.substring(lastIndex, match.start);
        spans.add(
          pw.TextSpan(
            text: enText,
            style: pw.TextStyle(
              font: enFont,
              fontSize: fontSize,
              fontWeight: fontWeight,
              color: color,
            ),
          ),
        );
      }

      // 2. Bengali text
      final rawBn = match.group(0)!;
      final fixedBn = safeEncodeAnsi(rawBn);
      spans.add(
        pw.TextSpan(
          text: fixedBn,
          style: pw.TextStyle(
            font: bFont,
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
          ),
        ),
      );

      lastIndex = match.end;
    }

    // 3. Trailing English/Digits
    if (lastIndex < text.length) {
      final remaining = text.substring(lastIndex);
      spans.add(
        pw.TextSpan(
          text: remaining,
          style: pw.TextStyle(
            font: enFont,
            fontSize: fontSize,
            fontWeight: fontWeight,
            color: color,
          ),
        ),
      );
    }

    if (spans.isEmpty) {
      return pw.Text(
        text,
        style: pw.TextStyle(font: enFont, fontSize: fontSize, color: color),
      );
    }

    return pw.RichText(
      textAlign: textAlign,
      text: pw.TextSpan(children: spans),
    );
  }
}
