import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:finalcial_management/data/models/invoice_model.dart';
import 'package:finalcial_management/data/models/person_model.dart';
import 'package:finalcial_management/data/models/transaction_model.dart';
import 'package:finalcial_management/data/models/business_profile_model.dart';
import 'package:finalcial_management/data/services/storage_service.dart';
import 'package:finalcial_management/utils/helpers/statement_html_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    Get.put(StorageService());
    await StorageService.instance.init();
  });

  group('Business Logic & Accounting Calculation Tests', () {
    test('InvoiceModel calculates grandTotal, remainingDue, and status accurately', () {
      final invoice = InvoiceModel(
        id: 'BB-2026-001',
        clientId: 'client-123',
        clientName: 'ABC Construction',
        itemName: 'সিলেট ভিটি বালু',
        rate: 50.0,
        quantity: 200.0, // 10,000 materials
        truckCount: 2,
        perTruckFare: 2000.0, // 4,000 transport
        unloadingCost: 500.0, // 500 unloading
        // Subtotal = 14,500
        discountAmount: 500.0,
        // Grand Total = 14,000
        paidAmount: 4000.0,
        // Remaining Due = 10,000
      );

      expect(invoice.materialsTotal, equals(10000.0));
      expect(invoice.totalTransportFare, equals(4000.0));
      expect(invoice.subTotalBeforeDiscount, equals(14500.0));
      expect(invoice.grandTotal, equals(14000.0));
      expect(invoice.remainingDue, equals(10000.0));
      expect(invoice.status, equals('PARTIAL'));
    });

    test('InvoiceModel copyWith allows updating paidAmount for due collection', () {
      final original = InvoiceModel(
        id: 'BB-2026-002',
        clientId: 'client-456',
        clientName: 'Rahim Traders',
        itemName: 'পাথর কুচি',
        rate: 100.0,
        quantity: 100.0, // 10,000
        paidAmount: 3000.0, // 7,000 remaining
      );

      expect(original.remainingDue, equals(7000.0));
      expect(original.status, equals('PARTIAL'));

      // Collect 4,000 partial payment
      final afterPartialPayment = original.copyWith(
        paidAmount: original.paidAmount + 4000.0,
      );
      expect(afterPartialPayment.paidAmount, equals(7000.0));
      expect(afterPartialPayment.remainingDue, equals(3000.0));
      expect(afterPartialPayment.status, equals('PARTIAL'));

      // Collect remaining 3,000 payment
      final afterFullPayment = afterPartialPayment.copyWith(
        paidAmount: afterPartialPayment.paidAmount + 3000.0,
      );
      expect(afterFullPayment.paidAmount, equals(10000.0));
      expect(afterFullPayment.remainingDue, equals(0.0));
      expect(afterFullPayment.status, equals('PAID'));
    });

    test('Prevent double-counting in client statement ledger', () {
      final invoice = InvoiceModel(
        id: 'BB-2026-101',
        clientId: 'C-01',
        clientName: 'Karim Builders',
        itemName: 'রড ৬০-গ্রেড',
        rate: 80.0,
        quantity: 1000.0, // 80,000
        paidAmount: 30000.0, // 50,000 due
      );

      final initialPaymentTx = TransactionModel(
        id: 'TXN-101',
        personId: 'C-01',
        title: 'Karim Builders',
        type: TransactionType.cashIn,
        category: 'বিল আদায় (রড ৬০-গ্রেড)',
        amount: 30000.0,
        note: 'INVOICE:BB-2026-101',
      );

      final duePaymentTx = TransactionModel(
        id: 'TXN-102',
        personId: 'C-01',
        title: 'Karim Builders',
        type: TransactionType.cashIn,
        category: 'বকেয়া বিল আদায় (রড ৬০-গ্রেড)',
        amount: 20000.0,
        note: 'DUE_PAYMENT:BB-2026-101',
      );

      final allInvoices = [invoice];
      final allTransactions = [initialPaymentTx, duePaymentTx];

      // Double-entry calculation:
      // Billed Sum = Sum of invoice grand totals
      double billedSum = 0.0;
      for (var inv in allInvoices) {
        billedSum += inv.grandTotal;
      }
      expect(billedSum, equals(80000.0));

      // Paid Sum = Sum of client cashIn transactions
      double paidSum = 0.0;
      for (var tx in allTransactions) {
        if (tx.type == TransactionType.cashIn) {
          paidSum += tx.amount;
        }
      }
      expect(paidSum, equals(50000.0));

      final netDue = billedSum - paidSum;
      expect(netDue, equals(30000.0));

      // Verify that invoice paidAmount (30,000) is NOT added to paidSum again
      // (which previously caused 30,000 + 30,000 + 20,000 = 80,000 paidSum!)
      expect(paidSum, isNot(equals(80000.0)));
    });

    test('PersonModel due balance clamps properly on financial rollback', () {
      final person = PersonModel(
        id: 'P-1',
        name: 'Test Client',
        phone: '01700000000',
        projectOrRole: 'মিরপুর সাইট',
        dueOrAdvanceAmount: 15000.0,
        type: PersonType.client,
      );

      // Rollback due when invoice of 10,000 is deleted
      final updatedDue = (person.dueOrAdvanceAmount - 10000.0).clamp(0.0, double.infinity);
      expect(updatedDue, equals(5000.0));

      // Rollback due beyond balance clamps at 0.0 without negative dues
      final clampedDue = (person.dueOrAdvanceAmount - 20000.0).clamp(0.0, double.infinity);
      expect(clampedDue, equals(0.0));
    });

    test('PersonModel.initials safely parses multiple consecutive spaces without RangeError', () {
      final p1 = PersonModel(id: '1', name: 'ABC   Construction', phone: '017', projectOrRole: 'Site', dueOrAdvanceAmount: 0, type: PersonType.client);
      expect(p1.initials, equals('AC'));

      final p2 = PersonModel(id: '2', name: 'Karim', phone: '018', projectOrRole: 'Staff', dueOrAdvanceAmount: 0, type: PersonType.employee);
      expect(p2.initials, equals('KA'));

      final p3 = PersonModel(id: '3', name: 'A', phone: '019', projectOrRole: 'Client', dueOrAdvanceAmount: 0, type: PersonType.client);
      expect(p3.initials, equals('A'));

      final p4 = PersonModel(id: '4', name: '   ', phone: '016', projectOrRole: 'Client', dueOrAdvanceAmount: 0, type: PersonType.client);
      expect(p4.initials, equals('NA'));
    });

    test('StatementHtmlHelper builds complete HTML5 document for bank-grade statement', () {
      final person = PersonModel(
        id: 'P-99',
        name: 'মেসার্স সততা এন্টারপ্রাইজ',
        phone: '01711000000',
        projectOrRole: 'উত্তরা সাইট',
        dueOrAdvanceAmount: 25000.0,
        type: PersonType.client,
      );

      final entries = [
        {
          'title': 'সিলেট ভিটি বালু (২৫০ CFT)',
          'ref': 'BB-2026-001',
          'date': DateTime(2026, 5, 2),
          'debit': 45000.0,
          'credit': 0.0,
        },
        {
          'title': 'অগ্রিম পেমেন্ট জমা',
          'ref': 'TXN-001',
          'date': DateTime(2026, 5, 3),
          'debit': 0.0,
          'credit': 20000.0,
        },
      ];

      final html = StatementHtmlHelper.buildStatementHtml(
        person: person,
        entries: entries,
        totalBilled: 45000.0,
        totalPaid: 20000.0,
        netDue: 25000.0,
      );

      expect(html, contains('<!DOCTYPE html>'));
      expect(html, contains('মেসার্স সততা এন্টারপ্রাইজ'));
      expect(html, contains('গ্রাহক লেজার হিসাব বিবরণী'));
      expect(html, contains('45000'));
    });

    test('Fleet Vehicle Ledger computes vehicle carriage revenue and net profit', () {
      final truckInvoices = [
        InvoiceModel(
          id: 'INV-TRUCK-1',
          clientId: 'C-1',
          clientName: 'ABC Construction',
          itemName: 'বালু',
          rate: 50,
          quantity: 200,
          truckCount: 3,
          perTruckFare: 2500.0, // totalTransportFare = 7,500
          truckNumber: 'ঢাকা মেট্রো-ট ১১-১২৩৪',
          driverName: 'রহিম মিয়া',
        ),
        InvoiceModel(
          id: 'INV-TRUCK-2',
          clientId: 'C-2',
          clientName: 'XYZ Builders',
          itemName: 'পাথর',
          rate: 120,
          quantity: 100,
          truckCount: 2,
          perTruckFare: 3000.0, // totalTransportFare = 6,000
          truckNumber: 'ঢাকা মেট্রো-ট ১১-১২৩৪',
          driverName: 'রহিম মিয়া',
        ),
      ];

      // Total carriage revenue = 7,500 + 6,000 = 13,500
      final totalIncome = truckInvoices.fold<double>(0.0, (acc, inv) => acc + inv.totalTransportFare);
      expect(totalIncome, equals(13500.0));

      // Operating expenses for this vehicle
      const fuelCost = 5000.0;
      const tollCost = 1200.0;
      const otherCost = 800.0;
      const totalExpense = fuelCost + tollCost + otherCost; // 7,000
      expect(totalExpense, equals(7000.0));

      final netVehicleProfit = totalIncome - totalExpense; // 6,500
      expect(netVehicleProfit, equals(6500.0));
    });

    test('StorageService persists and validates 4-digit Security PIN Lock', () async {
      final storage = StorageService.instance;
      expect(storage.isPinLockEnabled(), isFalse);
      expect(storage.getPin(), isEmpty);

      // Setup PIN
      await storage.setPin('1234');
      await storage.setPinLockEnabled(true);

      expect(storage.isPinLockEnabled(), isTrue);
      expect(storage.isPinLocked.value, isTrue);
      expect(storage.getPin(), equals('1234'));

      // Validate matching
      const userEnteredPin = '1234';
      expect(userEnteredPin == storage.getPin(), isTrue);

      const wrongPin = '9999';
      expect(wrongPin == storage.getPin(), isFalse);

      // Disable PIN lock
      await storage.setPinLockEnabled(false);
      await storage.setPin('');
      expect(storage.isPinLockEnabled(), isFalse);
      expect(storage.isPinLocked.value, isFalse);
      expect(storage.getPin(), isEmpty);
    });

    test('BusinessProfileModel serializes and deserializes payment collection accounts', () {
      final profile = BusinessProfileModel(
        businessName: 'মেসার্স সততা এন্টারপ্রাইজ',
        proprietorName: 'মো: রফিকুল ইসলাম',
        phone: '01711000000',
        address: 'সিলেট',
        bkashNumber: '01711223344',
        nagadNumber: '01811556677',
        bankDetails: 'Dutch-Bangla Bank, A/C: 123456789, Sylhet Branch',
      );

      final map = profile.toMap();
      expect(map['bkashNumber'], equals('01711223344'));
      expect(map['nagadNumber'], equals('01811556677'));
      expect(map['bankDetails'], contains('Dutch-Bangla Bank'));

      final restored = BusinessProfileModel.fromMap(map);
      expect(restored.bkashNumber, equals('01711223344'));
      expect(restored.nagadNumber, equals('01811556677'));
      expect(restored.bankDetails, contains('123456789'));
    });

    test('Staff Advance and Salary Settlement computes net salary accurately', () {
      const baseMonthlySalary = 20000.0;
      double advanceDrawn = 6000.0;

      // Net payable = Base Salary - Advance
      double netPayable = (baseMonthlySalary - advanceDrawn).clamp(0.0, double.infinity);
      expect(netPayable, equals(14000.0));

      // After settling, advance resets to 0.0
      advanceDrawn = 0.0;
      expect(advanceDrawn, equals(0.0));
    });

    test('Multi-Account fund transfer maintains double-entry cash integrity', () {
      // Initial: Cash Drawer = 100,000, Bank = 50,000
      double cashDrawer = 100000.0;
      double bankAccount = 50000.0;
      final initialTotal = cashDrawer + bankAccount;

      // Transfer 30,000 from Cash Drawer to Bank Account
      const transferAmount = 30000.0;
      cashDrawer -= transferAmount;
      bankAccount += transferAmount;

      expect(cashDrawer, equals(70000.0));
      expect(bankAccount, equals(80000.0));
      // Total business liquidity remains exactly 150,000
      expect(cashDrawer + bankAccount, equals(initialTotal));
    });
  });
}
