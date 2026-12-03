import 'package:get/get.dart';
import '../../../data/models/person_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/services/database_service.dart';

class TransactionProfileController extends GetxController {
  final RxMap<String, dynamic> personData = <String, dynamic>{}.obs;
  final RxList<Map<String, dynamic>> transactions = <Map<String, dynamic>>[].obs;

  final RxDouble totalBilled = 0.0.obs;
  final RxDouble totalPaid = 0.0.obs;
  final RxDouble netDue = 0.0.obs;

  PersonModel get currentPersonModel {
    final data = personData;
    return PersonModel(
      id: data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      projectOrRole: data['sub']?.toString() ?? data['projectOrRole']?.toString() ?? '',
      assignedTruckNumber: data['assignedTruckNumber']?.toString(),
      dueOrAdvanceAmount: (data['due'] ?? data['dueOrAdvanceAmount'] as num?)?.toDouble() ?? 0.0,
      type: data['type'] == 'employee' ? PersonType.employee : PersonType.client,
      isNew: data['isNew'] == 1 || data['isNew'] == true,
    );
  }

  void loadProfile(Map<String, dynamic> person) {
    personData.value = person;

    final personId = person['id']?.toString() ?? '';
    final personName = (person['name']?.toString() ?? '').trim().toLowerCase();
    final personPhone = (person['phone']?.toString() ?? '').replaceAll(RegExp(r'[^\d]'), '');
    final isClient = person['type'] == 'client' || person['type'] == PersonType.client.name;

    final db = DatabaseService.instance;
    final List<Map<String, dynamic>> ledgerList = [];

    double billedSum = 0.0;
    double paidSum = 0.0;

    // 1. Fetch matching invoices from SQLite
    final allInvoices = db.getAllInvoices();
    final allTx = db.getAllTransactions();

    final matchingInvoices = allInvoices.where((inv) {
      final invName = inv.clientName.trim().toLowerCase();
      final invPhone = inv.clientPhone.replaceAll(RegExp(r'[^\d]'), '');
      return (personId.isNotEmpty && inv.clientId == personId) ||
          (personName.isNotEmpty && invName == personName) ||
          (personPhone.isNotEmpty && invPhone.isNotEmpty && (invPhone == personPhone || invPhone.endsWith(personPhone) || personPhone.endsWith(invPhone)));
    }).toList();

    for (var inv in matchingInvoices) {
      billedSum += inv.grandTotal;

      ledgerList.add({
        'title': '${inv.itemName} (${inv.quantity.toStringAsFixed(0)} ${inv.unitType})',
        'subtitle': 'চালান #${inv.id} · ${inv.truckCount} ট্রাক · ${_formatDate(inv.date)}',
        'amount': inv.grandTotal.toInt(),
        'status': inv.remainingDue <= 0 ? 'paid' : 'billed',
        'details': 'মোট বিল: ৳${inv.grandTotal.toInt()} · আদায়: ৳${inv.paidAmount.toInt()} · বকেয়া: ৳${inv.remainingDue.toInt()}',
        'date': inv.date,
        'debit': inv.grandTotal,
        'credit': 0.0,
        'ref': inv.id,
      });

      // Backward compatibility for legacy data without linked transaction:
      final hasLinkedTx = allTx.any((tx) =>
          tx.note != null && (tx.note!.contains(inv.id) || tx.note!.contains('INVOICE:${inv.id}')));
      if (!hasLinkedTx && inv.paidAmount > 0) {
        paidSum += inv.paidAmount;
        ledgerList.add({
          'title': 'চালান নগদ জমা',
          'subtitle': '${inv.paymentMethod} · চালান #${inv.id} · ${_formatDate(inv.date)}',
          'amount': inv.paidAmount.toInt(),
          'status': 'paid',
          'details': 'চালানের সাথে নগদ/অগ্রিম পরিশোধ',
          'date': inv.date,
          'debit': 0.0,
          'credit': inv.paidAmount,
          'ref': 'PAY-${inv.id}',
        });
      }
    }

    // 2. Fetch matching transactions from SQLite
    final matchingTx = allTx.where((tx) {
      final txTitle = tx.title.trim().toLowerCase();
      return (personId.isNotEmpty && tx.personId == personId) ||
          (personName.isNotEmpty && (txTitle == personName || txTitle.contains(personName)));
    }).toList();

    for (var tx in matchingTx) {
      if (tx.type == TransactionType.cashIn) {
        paidSum += tx.amount;
        ledgerList.add({
          'title': tx.category.isNotEmpty ? tx.category : 'নগদ জমা প্রাপ্তি',
          'subtitle': '${tx.paymentMethod} · ${_formatDate(tx.date)}',
          'amount': tx.amount.toInt(),
          'status': 'paid',
          'details': tx.note ?? 'হিসাবে ক্রেডিট হয়েছে',
          'date': tx.date,
          'debit': 0.0,
          'credit': tx.amount,
          'ref': tx.id,
        });
      } else {
        billedSum += tx.amount;
        ledgerList.add({
          'title': tx.category.isNotEmpty ? tx.category : 'খরচ / ট্রিপ বাবদ',
          'subtitle': '${tx.paymentMethod} · ${_formatDate(tx.date)}',
          'amount': tx.amount.toInt(),
          'status': 'billed',
          'details': tx.note ?? 'হিসাবে ডেবিট হয়েছে',
          'date': tx.date,
          'debit': tx.amount,
          'credit': 0.0,
          'ref': tx.id,
        });
      }
    }

    // 3. Fallback: If no DB transactions yet, but person has an initial balance
    final initialDue = (person['due'] ?? person['dueOrAdvanceAmount'] as num?)?.toDouble() ?? 0.0;
    if (ledgerList.isEmpty && initialDue > 0) {
      billedSum = initialDue;
      paidSum = 0.0;
      ledgerList.add({
        'title': isClient ? 'পূর্বের প্রারম্ভিক বকেয়া' : 'অগ্রিম বেতন / খোরাকি',
        'subtitle': 'প্রারম্ভিক ব্যালেন্স (Opening Balance)',
        'amount': initialDue.toInt(),
        'status': 'billed',
        'details': 'হিসাব খোলার সময় লিপিবদ্ধ',
        'date': DateTime.now().subtract(const Duration(days: 1)),
        'debit': initialDue,
        'credit': 0.0,
        'ref': 'OPEN-BAL',
      });
    } else if (ledgerList.isEmpty && (personId == '1' || personId == '2' || personName.contains('abc') || personName.contains('rahim'))) {
      // Demo accounts initial sample
      if (isClient) {
        billedSum = 243000.0;
        paidSum = 198000.0;
        ledgerList.addAll([
          {
            'title': 'বালু সরবরাহ — সিলেট ভিটি',
            'subtitle': '৩ ট্রাক × ২৫০ cft · ২ মে ২০২৬',
            'amount': 243000,
            'status': 'billed',
            'details': 'গাড়ি ভাড়া: ৳১২,০০০/ট্রাক',
            'date': DateTime(2026, 5, 2),
            'debit': 243000.0,
            'credit': 0.0,
            'ref': 'MEMO-2026-001',
          },
          {
            'title': 'অগ্রিম পেমেন্ট জমা',
            'subtitle': 'bKash মার্চেন্ট অ্যাকাউন্ট · ১৫ এপ্রিল ২০২৬',
            'amount': 198000,
            'status': 'paid',
            'details': 'ট্রানজেকশন আইডি: TxN98432',
            'date': DateTime(2026, 4, 15),
            'debit': 0.0,
            'credit': 198000.0,
            'ref': 'TXN-98432',
          },
        ]);
      } else {
        billedSum = 28000.0;
        paidSum = 20000.0;
        ledgerList.addAll([
          {
            'title': 'ঢাকা-চট্টগ্রাম ট্রিপ #৪৫',
            'subtitle': 'মাল লোড ও ট্রিপ খরচ · ১০ মে ২০২৬',
            'amount': 28000,
            'status': 'billed',
            'details': 'ভাড়া: ৳৪,০০০/গাড়ি · পেমেন্ট: bKash',
            'date': DateTime(2026, 5, 10),
            'debit': 28000.0,
            'credit': 0.0,
            'ref': 'TRIP-45',
          },
          {
            'title': 'বেতন ও খোরাকি বিতরণ',
            'subtitle': 'ক্যাশ পেমেন্ট · ৩০ এপ্রিল ২০২৬',
            'amount': 20000,
            'status': 'paid',
            'details': 'হাতে হাতে পরিশোধ',
            'date': DateTime(2026, 4, 30),
            'debit': 0.0,
            'credit': 20000.0,
            'ref': 'SAL-APR',
          },
        ]);
      }
    }

    // Sort entries descending for display
    ledgerList.sort((a, b) {
      final aDate = a['date'] as DateTime? ?? DateTime.now();
      final bDate = b['date'] as DateTime? ?? DateTime.now();
      return bDate.compareTo(aDate);
    });

    totalBilled.value = billedSum;
    totalPaid.value = paidSum;
    netDue.value = (billedSum - paidSum).clamp(0.0, double.infinity);
    transactions.value = ledgerList;
  }

  String _formatDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
