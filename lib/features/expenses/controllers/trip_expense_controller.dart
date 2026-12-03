import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/trip_expense_model.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/trip_expense_repository.dart';
import '../../../data/repositories/ledger_repository.dart';
import 'package:finalcial_management/features/dashboard/screens/reports/controllers/ledger_controller.dart';

class TripExpenseController extends GetxController {
  static TripExpenseController get instance => Get.find();

  final TripExpenseRepository repository;
  final LedgerRepository ledgerRepository;

  TripExpenseController({
    TripExpenseRepository? repo,
    LedgerRepository? ledgerRepo,
  })  : repository = repo ?? TripExpenseRepositoryImpl(),
        ledgerRepository = ledgerRepo ?? LedgerRepositoryImpl();

  // Form text editing controllers
  final vehicleNumberController = TextEditingController();
  final driverNameController = TextEditingController();
  final fuelExpenseController = TextEditingController();
  final tollExpenseController = TextEditingController();
  final otherExpenseController = TextEditingController();

  // Payment method selection (Cash, bKash, Bank, etc.)
  RxString selectedPaymentMethod = 'Cash'.obs;

  // Real-time calculated total trip expense
  RxDouble totalTripExpense = 0.0.obs;

  @override
  void onInit() {
    super.onInit();
    // Auto-recalculate total expense when any expense field changes
    fuelExpenseController.addListener(_calculateTotalExpense);
    tollExpenseController.addListener(_calculateTotalExpense);
    otherExpenseController.addListener(_calculateTotalExpense);
  }

  void _calculateTotalExpense() {
    double fuel = double.tryParse(fuelExpenseController.text) ?? 0.0;
    double toll = double.tryParse(tollExpenseController.text) ?? 0.0;
    double other = double.tryParse(otherExpenseController.text) ?? 0.0;

    totalTripExpense.value = fuel + toll + other;
  }

  void updatePaymentMethod(String method) {
    selectedPaymentMethod.value = method;
  }

  Future<bool> saveExpense() async {
    final vehicle = vehicleNumberController.text.trim();
    final driver = driverNameController.text.trim();
    final fuel = double.tryParse(fuelExpenseController.text.trim()) ?? 0.0;
    final toll = double.tryParse(tollExpenseController.text.trim()) ?? 0.0;
    final other = double.tryParse(otherExpenseController.text.trim()) ?? 0.0;
    final total = fuel + toll + other;

    if (total <= 0) {
      Get.snackbar(
        'সতর্কবার্তা',
        'দয়া করে খরচের সঠিক পরিমাণ লিখুন',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return false;
    }

    final expenseId = 'EXP-${DateTime.now().millisecondsSinceEpoch}';

    // 1. Save trip expense record
    final tripExpense = TripExpenseModel(
      id: expenseId,
      vehicleNumber: vehicle.isEmpty ? 'N/A' : vehicle,
      driverName: driver.isEmpty ? 'N/A' : driver,
      fuelExpense: fuel,
      tollExpense: toll,
      otherExpense: other,
      paymentMethod: selectedPaymentMethod.value,
      date: DateTime.now(),
    );
    await repository.addTripExpense(tripExpense);

    // 2. Create cash-out transaction in central ledger for accounting integrity
    final transaction = TransactionModel(
      id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
      title: driver.isNotEmpty ? '$driver ($vehicle)' : 'গাড়ি খরচ ($vehicle)',
      type: TransactionType.cashOut,
      category: 'ট্রিপ খরচ (তেল: ৳$fuel, টোল: ৳$toll)',
      amount: total,
      paymentMethod: selectedPaymentMethod.value,
      date: DateTime.now(),
    );
    await ledgerRepository.addTransaction(transaction);

    // Refresh ledger controller if active
    if (Get.isRegistered<LedgerController>()) {
      LedgerController.instance.loadLedgerData();
    }

    clearForm();
    return true;
  }

  void clearForm() {
    vehicleNumberController.clear();
    driverNameController.clear();
    fuelExpenseController.clear();
    tollExpenseController.clear();
    otherExpenseController.clear();
    selectedPaymentMethod.value = 'Cash';
    totalTripExpense.value = 0.0;
  }

  @override
  void onClose() {
    vehicleNumberController.dispose();
    driverNameController.dispose();
    fuelExpenseController.dispose();
    tollExpenseController.dispose();
    otherExpenseController.dispose();
    super.onClose();
  }
}
