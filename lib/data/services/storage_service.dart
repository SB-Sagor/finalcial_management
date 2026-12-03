import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/person_model.dart';
import '../models/transaction_model.dart';
import '../models/invoice_model.dart';
import '../models/trip_expense_model.dart';
import '../models/business_profile_model.dart';

class StorageService extends GetxService {
  static StorageService get instance => Get.find();
  late final SharedPreferences _prefs;

  // Storage Keys
  static const String _themeKey = 'isDarkMode';
  static const String _langKey = 'languageCode';
  static const String _peopleKey = 'business_people';
  static const String _transactionsKey = 'business_transactions';
  static const String _invoicesKey = 'business_invoices';
  static const String _tripExpensesKey = 'business_trip_expenses';
  static const String _businessProfileKey = 'business_profile';
  static const String _pinLockEnabledKey = 'pin_lock_enabled';
  static const String _pinCodeKey = 'pin_security_code';

  final RxBool isPinLocked = false.obs;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    isPinLocked.value = isPinLockEnabled();
    await _seedInitialDataIfEmpty();
    return this;
  }

  // --- Security & PIN Lock ---
  bool isPinLockEnabled() => _prefs.getBool(_pinLockEnabledKey) ?? false;
  Future<void> setPinLockEnabled(bool enabled) async {
    await _prefs.setBool(_pinLockEnabledKey, enabled);
    isPinLocked.value = enabled;
  }

  String getPin() => _prefs.getString(_pinCodeKey) ?? '';
  Future<void> setPin(String pin) async => await _prefs.setString(_pinCodeKey, pin);

  // --- Theme & Language ---
  bool getThemeMode() => _prefs.getBool(_themeKey) ?? false;
  Future<void> saveThemeMode(bool isDark) async => await _prefs.setBool(_themeKey, isDark);

  String getLanguage() => _prefs.getString(_langKey) ?? 'mix';
  Future<void> saveLanguage(String langCode) async => await _prefs.setString(_langKey, langCode);

  // --- People (Clients & Employees) Storage ---
  List<PersonModel> getPeople() {
    final rawJson = _prefs.getString(_peopleKey);
    if (rawJson == null || rawJson.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(rawJson);
      return decoded.map((e) => PersonModel.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePeople(List<PersonModel> people) async {
    final encoded = jsonEncode(people.map((e) => e.toMap()).toList());
    await _prefs.setString(_peopleKey, encoded);
  }

  // --- Transactions (Ledger) Storage ---
  List<TransactionModel> getTransactions() {
    final rawJson = _prefs.getString(_transactionsKey);
    if (rawJson == null || rawJson.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(rawJson);
      return decoded.map((e) => TransactionModel.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTransactions(List<TransactionModel> transactions) async {
    final encoded = jsonEncode(transactions.map((e) => e.toMap()).toList());
    await _prefs.setString(_transactionsKey, encoded);
  }

  // --- Invoices Storage ---
  List<InvoiceModel> getInvoices() {
    final rawJson = _prefs.getString(_invoicesKey);
    if (rawJson == null || rawJson.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(rawJson);
      return decoded.map((e) => InvoiceModel.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveInvoices(List<InvoiceModel> invoices) async {
    final encoded = jsonEncode(invoices.map((e) => e.toMap()).toList());
    await _prefs.setString(_invoicesKey, encoded);
  }

  // --- Trip Expenses Storage ---
  List<TripExpenseModel> getTripExpenses() {
    final rawJson = _prefs.getString(_tripExpensesKey);
    if (rawJson == null || rawJson.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(rawJson);
      return decoded.map((e) => TripExpenseModel.fromMap(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveTripExpenses(List<TripExpenseModel> expenses) async {
    final encoded = jsonEncode(expenses.map((e) => e.toMap()).toList());
    await _prefs.setString(_tripExpensesKey, encoded);
  }

  // --- Business Profile Storage ---
  BusinessProfileModel getBusinessProfile() {
    final rawJson = _prefs.getString(_businessProfileKey);
    if (rawJson == null || rawJson.isEmpty) {
      return BusinessProfileModel(
        businessName: 'মেসার্স সততা এন্টারপ্রাইজ',
        proprietorName: 'প্রোপাইটর',
        phone: '০১৭১১-০০০০০০',
        address: 'সিলেট সদর, সিলেট',
        tagline: 'বালু, পাথর ও নির্মাণ সামগ্রী সরবরাহকারী',
      );
    }
    try {
      final Map<String, dynamic> decoded = jsonDecode(rawJson);
      return BusinessProfileModel.fromMap(decoded);
    } catch (_) {
      return BusinessProfileModel(
        businessName: 'মেসার্স সততা এন্টারপ্রাইজ',
        proprietorName: 'প্রোপাইটর',
        phone: '০১৭১১-০০০০০০',
        address: 'সিলেট সদর, সিলেট',
        tagline: 'বালু, পাথর ও নির্মাণ সামগ্রী সরবরাহকারী',
      );
    }
  }

  Future<void> saveBusinessProfile(BusinessProfileModel profile) async {
    final encoded = jsonEncode(profile.toMap());
    await _prefs.setString(_businessProfileKey, encoded);
  }

  /// Exports all business records as a single consolidated JSON string
  String exportBackupJson() {
    final Map<String, dynamic> backup = {
      'version': '1.0',
      'exported_at': DateTime.now().toIso8601String(),
      'business_profile': getBusinessProfile().toMap(),
      'people': getPeople().map((e) => e.toMap()).toList(),
      'transactions': getTransactions().map((e) => e.toMap()).toList(),
      'invoices': getInvoices().map((e) => e.toMap()).toList(),
      'trip_expenses': getTripExpenses().map((e) => e.toMap()).toList(),
    };
    return jsonEncode(backup);
  }

  /// Restores all business records from a backup JSON string
  Future<bool> restoreFromBackupJson(String jsonString) async {
    try {
      final Map<String, dynamic> decoded = jsonDecode(jsonString);
      if (decoded.containsKey('business_profile')) {
        await saveBusinessProfile(BusinessProfileModel.fromMap(decoded['business_profile']));
      }
      if (decoded.containsKey('people')) {
        final List<dynamic> list = decoded['people'];
        await savePeople(list.map((e) => PersonModel.fromMap(e as Map<String, dynamic>)).toList());
      }
      if (decoded.containsKey('transactions')) {
        final List<dynamic> list = decoded['transactions'];
        await saveTransactions(list.map((e) => TransactionModel.fromMap(e as Map<String, dynamic>)).toList());
      }
      if (decoded.containsKey('invoices')) {
        final List<dynamic> list = decoded['invoices'];
        await saveInvoices(list.map((e) => InvoiceModel.fromMap(e as Map<String, dynamic>)).toList());
      }
      if (decoded.containsKey('trip_expenses')) {
        final List<dynamic> list = decoded['trip_expenses'];
        await saveTripExpenses(list.map((e) => TripExpenseModel.fromMap(e as Map<String, dynamic>)).toList());
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Seeds initial realistic demo data if storage is empty on first install
  Future<void> _seedInitialDataIfEmpty() async {
    if (!_prefs.containsKey(_peopleKey)) {
      final initialPeople = [
        PersonModel(
          id: '1',
          name: 'ABC Construction',
          phone: '01711000000',
          projectOrRole: 'সিলেট ভিটি বালু সরবরাহ',
          dueOrAdvanceAmount: 45000,
          type: PersonType.client,
        ),
        PersonModel(
          id: '2',
          name: 'Rahim Mia',
          phone: '01811000000',
          projectOrRole: 'ড্রাইভার',
          assignedTruckNumber: 'ঢাকা মেট্রো-ট ১১-১২৩৪',
          dueOrAdvanceAmount: 0,
          type: PersonType.employee,
        ),
        PersonModel(
          id: '3',
          name: 'M/S Satata Traders',
          phone: '01911000000',
          projectOrRole: 'পাথর ও রড সাপ্লাই',
          dueOrAdvanceAmount: 120000,
          type: PersonType.client,
          isNew: true,
        ),
        PersonModel(
          id: '4',
          name: 'Karim Uddin',
          phone: '01611000000',
          projectOrRole: 'হেলপার',
          assignedTruckNumber: 'ঢাকা মেট্রো-ট ৫৫-৯৯০০',
          dueOrAdvanceAmount: 3500,
          type: PersonType.employee,
          isNew: true,
        ),
      ];
      await savePeople(initialPeople);
    }

    if (!_prefs.containsKey(_transactionsKey)) {
      final initialTransactions = [
        TransactionModel(
          id: 'TXN-001',
          title: 'ABC Construction',
          type: TransactionType.cashIn,
          category: 'বালু সরবরাহ কালেকশন',
          amount: 198000.0,
          paymentMethod: 'bKash',
        ),
        TransactionModel(
          id: 'TXN-002',
          title: 'রহিম মিয়া (ড্রাইভার)',
          type: TransactionType.cashOut,
          category: 'জ্বালানি ও তেল খরচ (ঢাকা-চট্টগ্রাম ট্রিপ)',
          amount: 14500.0,
          paymentMethod: 'Cash',
        ),
        TransactionModel(
          id: 'TXN-003',
          title: 'মেসার্স সততা ট্রেডার্স',
          type: TransactionType.cashIn,
          category: 'অগ্রিম বুকিং পেমেন্ট',
          amount: 50000.0,
          paymentMethod: 'Bank',
        ),
        TransactionModel(
          id: 'TXN-004',
          title: 'মেঘনা ঘাট টোল প্লাজা',
          type: TransactionType.cashOut,
          category: 'ট্রাক #০৩ টোল বিল',
          amount: 1200.0,
          paymentMethod: 'Cash',
        ),
      ];
      await saveTransactions(initialTransactions);
    }
  }
}
