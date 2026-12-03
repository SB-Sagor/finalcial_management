import 'dart:async';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../models/person_model.dart';
import '../models/transaction_model.dart';
import '../models/invoice_model.dart';
import '../models/trip_expense_model.dart';
import '../models/business_profile_model.dart';
import 'storage_service.dart';

/// DatabaseService is an enterprise SQLite database manager for BusinessBro.
/// It uses the singleton pattern and GetxService lifecycle.
///
/// Educational architecture concepts used:
/// 1. SQLite Database Instance: Handled via `openDatabase` with schema versioning.
/// 2. Schema Lifecycle: `onCreate` executes DDL statements on initial installation.
/// 3. Memory Cache Buffer: Provides 0ms instantaneous read operations for UI screens,
///    while persisting writes asynchronously to the disk.
/// 4. Parameterized SQL: Protects against SQL injection using `whereArgs` and safe maps.
class DatabaseService extends GetxService {
  static DatabaseService get instance => Get.find();

  static const String _dbName = 'business_bro.db';
  static const int _dbVersion = 3;

  // Table Names
  static const String tablePeople = 'people';
  static const String tableTransactions = 'transactions';
  static const String tableInvoices = 'invoices';
  static const String tableTripExpenses = 'trip_expenses';
  static const String tableBusinessProfile = 'business_profile';

  Database? _db;
  Database get db => _db!;

  // In-Memory Reactive Cache for 0ms UI access
  final RxList<PersonModel> cachedPeople = <PersonModel>[].obs;
  final RxList<TransactionModel> cachedTransactions = <TransactionModel>[].obs;
  final RxList<InvoiceModel> cachedInvoices = <InvoiceModel>[].obs;
  final RxList<TripExpenseModel> cachedTripExpenses = <TripExpenseModel>[].obs;
  late final Rx<BusinessProfileModel> cachedBusinessProfile;

  /// Initializes the SQLite database and loads stored records into cache
  Future<DatabaseService> init() async {
    final dbFolder = await getDatabasesPath();
    final dbPath = p.join(dbFolder, _dbName);

    _db = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );

    // Initial business profile fallback
    cachedBusinessProfile = BusinessProfileModel(
      businessName: 'মেসার্স সততা এন্টারপ্রাইজ',
      proprietorName: 'প্রোপাইটর',
      phone: '০১৭১১-০০০০০০',
      address: 'সিলেট সদর, সিলেট',
      tagline: 'বালু, পাথর ও নির্মাণ সামগ্রী সরবরাহকারী',
    ).obs;

    // Load data from disk into memory
    await _loadAllDataFromDatabase();

    // Check if initial seeding or migration from SharedPreferences is required
    await _seedOrMigrateIfEmpty();

    return this;
  }

  /// DDL (Data Definition Language) table creation callback
  Future<void> _onCreate(Database db, int version) async {
    // 1. People Table (Clients & Staff Directory)
    await db.execute('''
      CREATE TABLE $tablePeople (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT,
        projectOrRole TEXT,
        assignedTruckNumber TEXT,
        dueOrAdvanceAmount REAL DEFAULT 0.0,
        type TEXT NOT NULL,
        isNew INTEGER DEFAULT 0,
        createdAt TEXT
      )
    ''');

    // 2. Transactions Table (Central Accounting Ledger)
    await db.execute('''
      CREATE TABLE $tableTransactions (
        id TEXT PRIMARY KEY,
        personId TEXT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        category TEXT,
        amount REAL NOT NULL,
        paymentMethod TEXT DEFAULT 'Cash',
        date TEXT NOT NULL,
        note TEXT
      )
    ''');

    // 3. Invoices Table (Customer Bill Memos)
    await db.execute('''
      CREATE TABLE $tableInvoices (
        id TEXT PRIMARY KEY,
        clientId TEXT,
        clientName TEXT NOT NULL,
        clientPhone TEXT DEFAULT '',
        deliverySite TEXT DEFAULT '',
        truckNumber TEXT DEFAULT '',
        driverName TEXT DEFAULT '',
        itemName TEXT NOT NULL,
        unitType TEXT DEFAULT 'CFT',
        rate REAL NOT NULL,
        quantity REAL NOT NULL,
        truckCount INTEGER DEFAULT 1,
        perTruckFare REAL DEFAULT 0.0,
        unloadingCost REAL DEFAULT 0.0,
        discountAmount REAL DEFAULT 0.0,
        paidAmount REAL DEFAULT 0.0,
        paymentMethod TEXT DEFAULT 'Cash',
        cftMeasurementDetails TEXT,
        memoLanguage TEXT DEFAULT 'bn',
        date TEXT NOT NULL
      )
    ''');

    // 4. Trip Expenses Table (Vehicle Fuel, Toll & Trip Log)
    await db.execute('''
      CREATE TABLE $tableTripExpenses (
        id TEXT PRIMARY KEY,
        vehicleNumber TEXT NOT NULL,
        driverName TEXT NOT NULL,
        fuelExpense REAL DEFAULT 0.0,
        tollExpense REAL DEFAULT 0.0,
        otherExpense REAL DEFAULT 0.0,
        paymentMethod TEXT DEFAULT 'Cash',
        date TEXT NOT NULL
      )
    ''');

    // 5. Business Profile Table (Company Branding)
    await db.execute('''
      CREATE TABLE $tableBusinessProfile (
        id INTEGER PRIMARY KEY DEFAULT 1,
        businessName TEXT NOT NULL,
        proprietorName TEXT,
        phone TEXT,
        address TEXT,
        tagline TEXT,
        bkashNumber TEXT DEFAULT '',
        nagadNumber TEXT DEFAULT '',
        bankDetails TEXT DEFAULT ''
      )
    ''');
  }

  /// Safe upgrade callback when migrating schema version
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _safeAddColumn(db, tableInvoices, 'clientPhone', 'TEXT DEFAULT ""');
      await _safeAddColumn(db, tableInvoices, 'deliverySite', 'TEXT DEFAULT ""');
      await _safeAddColumn(db, tableInvoices, 'truckNumber', 'TEXT DEFAULT ""');
      await _safeAddColumn(db, tableInvoices, 'driverName', 'TEXT DEFAULT ""');
      await _safeAddColumn(db, tableInvoices, 'unitType', 'TEXT DEFAULT "CFT"');
      await _safeAddColumn(db, tableInvoices, 'unloadingCost', 'REAL DEFAULT 0.0');
      await _safeAddColumn(db, tableInvoices, 'discountAmount', 'REAL DEFAULT 0.0');
      await _safeAddColumn(db, tableInvoices, 'paymentMethod', 'TEXT DEFAULT "Cash"');
      await _safeAddColumn(db, tableInvoices, 'memoLanguage', 'TEXT DEFAULT "bn"');
    }
    if (oldVersion < 3) {
      await _safeAddColumn(db, tableBusinessProfile, 'bkashNumber', 'TEXT DEFAULT ""');
      await _safeAddColumn(db, tableBusinessProfile, 'nagadNumber', 'TEXT DEFAULT ""');
      await _safeAddColumn(db, tableBusinessProfile, 'bankDetails', 'TEXT DEFAULT ""');
    }
  }

  Future<void> _safeAddColumn(Database db, String table, String column, String type) async {
    try {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $type');
    } catch (_) {
      // Column might already exist
    }
  }

  /// Reads all database tables into the in-memory cache
  Future<void> _loadAllDataFromDatabase() async {
    // 1. Load People
    final peopleMaps = await _db!.query(tablePeople, orderBy: 'name ASC');
    cachedPeople.value = peopleMaps.map((m) => PersonModel.fromMap(m)).toList();

    // 2. Load Transactions (Newest transactions first)
    final txMaps = await _db!.query(tableTransactions, orderBy: 'date DESC');
    cachedTransactions.value = txMaps.map((m) => TransactionModel.fromMap(m)).toList();

    // 3. Load Invoices (Newest invoices first)
    final invMaps = await _db!.query(tableInvoices, orderBy: 'date DESC');
    cachedInvoices.value = invMaps.map((m) => InvoiceModel.fromMap(m)).toList();

    // 4. Load Trip Expenses
    final expMaps = await _db!.query(tableTripExpenses, orderBy: 'date DESC');
    cachedTripExpenses.value = expMaps.map((m) => TripExpenseModel.fromMap(m)).toList();

    // 5. Load Business Profile
    final profileMaps = await _db!.query(tableBusinessProfile, where: 'id = ?', whereArgs: [1]);
    if (profileMaps.isNotEmpty) {
      cachedBusinessProfile.value = BusinessProfileModel.fromMap(profileMaps.first);
    }
  }

  /// Seeds demo data if database is empty or migrates previous SharedPreferences data
  Future<void> _seedOrMigrateIfEmpty() async {
    // Check if previous data exists in SharedPreferences
    final storage = StorageService.instance;
    final storedPeople = storage.getPeople();

    if (cachedPeople.isEmpty) {
      if (storedPeople.isNotEmpty) {
        // Migrate existing SharedPreferences data into SQLite
        for (var p in storedPeople) {
          await insertPerson(p);
        }
        for (var tx in storage.getTransactions()) {
          await insertTransaction(tx);
        }
        for (var inv in storage.getInvoices()) {
          await insertInvoice(inv);
        }
        for (var exp in storage.getTripExpenses()) {
          await insertTripExpense(exp);
        }
        await saveBusinessProfile(storage.getBusinessProfile());
      } else {
        // Fresh install: Seed realistic Bangladeshi construction demo records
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
        for (var person in initialPeople) {
          await insertPerson(person);
        }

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
        for (var tx in initialTransactions) {
          await insertTransaction(tx);
        }

        await saveBusinessProfile(storage.getBusinessProfile());
      }
    }
  }

  // ==========================================
  // 1. PEOPLE (CLIENTS & EMPLOYEES) CRUD
  // ==========================================

  /// Insert a new person into SQLite and update memory cache
  Future<void> insertPerson(PersonModel person) async {
    await _db!.insert(
      tablePeople,
      person.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    cachedPeople.removeWhere((p) => p.id == person.id);
    cachedPeople.insert(0, person);
  }

  /// Get all people synchronously from cache
  List<PersonModel> getAllPeople() => List.unmodifiable(cachedPeople);

  /// Update person record in SQLite and cache
  Future<void> updatePerson(PersonModel person) async {
    await _db!.update(
      tablePeople,
      person.toMap(),
      where: 'id = ?',
      whereArgs: [person.id],
    );
    final index = cachedPeople.indexWhere((p) => p.id == person.id);
    if (index != -1) {
      cachedPeople[index] = person;
    }
  }

  /// Update outstanding due or advance amount for a person
  Future<void> updatePersonDue(String id, double newDue) async {
    await _db!.update(
      tablePeople,
      {'dueOrAdvanceAmount': newDue},
      where: 'id = ?',
      whereArgs: [id],
    );
    final index = cachedPeople.indexWhere((p) => p.id == id);
    if (index != -1) {
      cachedPeople[index] = cachedPeople[index].copyWith(dueOrAdvanceAmount: newDue);
    }
  }

  /// Delete person from SQLite and cache
  Future<void> deletePerson(String id) async {
    await _db!.delete(
      tablePeople,
      where: 'id = ?',
      whereArgs: [id],
    );
    cachedPeople.removeWhere((p) => p.id == id);
  }

  // ==========================================
  // 2. TRANSACTIONS (LEDGER) CRUD
  // ==========================================

  /// Insert a transaction record into SQLite and memory cache
  Future<void> insertTransaction(TransactionModel transaction) async {
    await _db!.insert(
      tableTransactions,
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final idx = cachedTransactions.indexWhere((t) => t.id == transaction.id);
    if (idx != -1) {
      cachedTransactions[idx] = transaction;
    } else {
      cachedTransactions.insert(0, transaction);
    }
  }

  /// Get all transactions synchronously from cache
  List<TransactionModel> getAllTransactions() => List.unmodifiable(cachedTransactions);

  /// Calculate total Cash In using SQLite aggregation
  double getTotalCashIn() {
    return cachedTransactions
        .where((t) => t.type == TransactionType.cashIn)
        .fold(0.0, (acc, item) => acc + item.amount);
  }

  /// Calculate total Cash Out using SQLite aggregation
  double getTotalCashOut() {
    return cachedTransactions
        .where((t) => t.type == TransactionType.cashOut)
        .fold(0.0, (acc, item) => acc + item.amount);
  }

  /// Delete transaction from SQLite and cache
  Future<void> deleteTransaction(String id) async {
    await _db!.delete(
      tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
    );
    cachedTransactions.removeWhere((t) => t.id == id);
  }

  // ==========================================
  // 3. INVOICES (BILL MEMOS) CRUD
  // ==========================================

  /// Insert an invoice record into SQLite and cache
  Future<void> insertInvoice(InvoiceModel invoice) async {
    await _db!.insert(
      tableInvoices,
      invoice.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final idx = cachedInvoices.indexWhere((i) => i.id == invoice.id);
    if (idx != -1) {
      cachedInvoices[idx] = invoice;
    } else {
      cachedInvoices.insert(0, invoice);
    }
  }

  /// Get all invoices synchronously from cache
  List<InvoiceModel> getAllInvoices() => List.unmodifiable(cachedInvoices);

  /// Delete invoice from SQLite and cache
  Future<void> deleteInvoice(String id) async {
    await _db!.delete(
      tableInvoices,
      where: 'id = ?',
      whereArgs: [id],
    );
    cachedInvoices.removeWhere((i) => i.id == id);
  }

  // ==========================================
  // 4. TRIP EXPENSES CRUD
  // ==========================================

  /// Insert trip expense into SQLite and cache
  Future<void> insertTripExpense(TripExpenseModel expense) async {
    await _db!.insert(
      tableTripExpenses,
      expense.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    final idx = cachedTripExpenses.indexWhere((e) => e.id == expense.id);
    if (idx != -1) {
      cachedTripExpenses[idx] = expense;
    } else {
      cachedTripExpenses.insert(0, expense);
    }
  }

  /// Get all trip expenses synchronously from cache
  List<TripExpenseModel> getAllTripExpenses() => List.unmodifiable(cachedTripExpenses);

  /// Delete trip expense from SQLite and cache
  Future<void> deleteTripExpense(String id) async {
    await _db!.delete(
      tableTripExpenses,
      where: 'id = ?',
      whereArgs: [id],
    );
    cachedTripExpenses.removeWhere((e) => e.id == id);
  }

  // ==========================================
  // 5. BUSINESS PROFILE CRUD
  // ==========================================

  /// Get business profile synchronously from cache
  BusinessProfileModel getBusinessProfile() => cachedBusinessProfile.value;

  /// Update business profile in SQLite and cache
  Future<void> saveBusinessProfile(BusinessProfileModel profile) async {
    final map = profile.toMap()..['id'] = 1;
    await _db!.insert(
      tableBusinessProfile,
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    cachedBusinessProfile.value = profile;
  }
}

