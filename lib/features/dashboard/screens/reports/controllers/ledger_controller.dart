import 'package:get/get.dart';
import 'package:finalcial_management/data/models/transaction_model.dart';
import 'package:finalcial_management/data/repositories/ledger_repository.dart';

class LedgerController extends GetxController {
  static LedgerController get instance => Get.find();

  final LedgerRepository repository;
  LedgerController({LedgerRepository? repo})
    : repository = repo ?? LedgerRepositoryImpl();

  // Real-time cash-in and cash-out tracking
  final RxDouble totalCashIn = 0.0.obs;
  final RxDouble totalCashOut = 0.0.obs;
  final RxDouble netBalance = 0.0.obs;

  // Multi-Account Balances
  final RxDouble cashDrawerBalance = 0.0.obs;
  final RxDouble bkashBalance = 0.0.obs;
  final RxDouble bankBalance = 0.0.obs;

  // Central business transactions ledger list
  final RxList<TransactionModel> allTransactions = <TransactionModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadLedgerData();
  }

  void loadLedgerData() {
    allTransactions.value = repository.getAllTransactions();
    _calculateSummary();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await repository.addTransaction(transaction);
    loadLedgerData();
  }

  Future<void> transferFunds({
    required String fromAccount,
    required String toAccount,
    required double amount,
    String note = '',
  }) async {
    final now = DateTime.now();
    final outTx = TransactionModel(
      id: 'TRF-OUT-${now.millisecondsSinceEpoch}',
      title: 'ফান্ড স্থানান্তর ($fromAccount ➔ $toAccount)',
      type: TransactionType.cashOut,
      category: 'ফান্ড ট্রান্সফার',
      amount: amount,
      paymentMethod: fromAccount,
      date: now,
      note: note.isNotEmpty ? note : 'ফান্ড ট্রান্সফার: $fromAccount থেকে $toAccount',
    );

    final inTx = TransactionModel(
      id: 'TRF-IN-${now.millisecondsSinceEpoch}',
      title: 'ফান্ড জমা ($fromAccount ➔ $toAccount)',
      type: TransactionType.cashIn,
      category: 'ফান্ড ট্রান্সফার',
      amount: amount,
      paymentMethod: toAccount,
      date: now,
      note: note.isNotEmpty ? note : 'ফান্ড জমা: $fromAccount থেকে $toAccount',
    );

    await repository.addTransaction(outTx);
    await repository.addTransaction(inTx);
    loadLedgerData();
  }

  void _calculateSummary() {
    totalCashIn.value = repository.getTotalCashIn();
    totalCashOut.value = repository.getTotalCashOut();
    netBalance.value = totalCashIn.value - totalCashOut.value;

    double cashInCash = 0, cashInBkash = 0, cashInBank = 0;
    double cashOutCash = 0, cashOutBkash = 0, cashOutBank = 0;

    for (var tx in allTransactions) {
      final method = tx.paymentMethod.toLowerCase();
      if (tx.type == TransactionType.cashIn) {
        if (method.contains('bkash') || method.contains('nagad')) {
          cashInBkash += tx.amount;
        } else if (method.contains('bank')) {
          cashInBank += tx.amount;
        } else {
          cashInCash += tx.amount;
        }
      } else {
        if (method.contains('bkash') || method.contains('nagad')) {
          cashOutBkash += tx.amount;
        } else if (method.contains('bank')) {
          cashOutBank += tx.amount;
        } else {
          cashOutCash += tx.amount;
        }
      }
    }

    cashDrawerBalance.value = cashInCash - cashOutCash;
    bkashBalance.value = cashInBkash - cashOutBkash;
    bankBalance.value = cashInBank - cashOutBank;
  }
}
