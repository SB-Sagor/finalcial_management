import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:printing/printing.dart';
import 'package:finalcial_management/data/services/storage_service.dart';
import 'package:finalcial_management/data/services/database_service.dart';
import 'package:finalcial_management/features/people/controllers/people_controller.dart';
import 'package:finalcial_management/features/dashboard/screens/reports/controllers/ledger_controller.dart';

class SyncBackupController extends GetxController {
  static SyncBackupController get instance => Get.find();

  // Sync status state: 'synced', 'offline', 'syncing'
  RxString syncStatus = 'synced'.obs;

  // Last backup timestamp
  RxString lastBackupTime = 'আজ, দুপুর ১২:১৫ PM'.obs;

  // Number of offline transactions pending upload
  RxInt pendingOfflineTransactions = 0.obs;

  RxInt totalLocalTransactions = 0.obs;
  RxInt totalLocalClients = 0.obs;
  RxInt totalLocalInvoices = 0.obs;

  @override
  void onInit() {
    super.onInit();
    refreshLocalStats();
  }

  void refreshLocalStats() {
    final db = DatabaseService.instance;
    totalLocalTransactions.value = db.getAllTransactions().length;
    totalLocalClients.value = db.getAllPeople().length;
    totalLocalInvoices.value = db.getAllInvoices().length;
  }

  // Simulated server cloud sync
  void triggerCloudSync() async {
    if (syncStatus.value == 'syncing') return;

    // Trigger syncing animation state
    syncStatus.value = 'syncing';

    // Simulated server response delay (2s)
    await Future.delayed(const Duration(seconds: 2));

    // Update state upon sync completion
    pendingOfflineTransactions.value = 0;
    syncStatus.value = 'synced';
    lastBackupTime.value = 'এইমাত্র (সফলভাবে ক্লাউডে সংরক্ষিত)';
    refreshLocalStats();

    Get.snackbar(
      'ক্লাউড সিঙ্ক সফল',
      'আপনার ডিভাইসের সমস্ত ডেটা সুরক্ষিতভাবে ক্লাউড সার্ভারে সিঙ্ক করা হয়েছে।',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade800,
      colorText: Colors.white,
    );
  }

  // Helper function to simulate offline mode when network is unavailable
  void simulateOfflineMode() {
    syncStatus.value = 'offline';
    pendingOfflineTransactions.value = 3;
  }

  // Export full JSON backup to clipboard
  Future<void> copyBackupJson() async {
    final json = StorageService.instance.exportBackupJson();
    await Clipboard.setData(ClipboardData(text: json));
    Get.snackbar(
      'ব্যাকআপ কপি করা হয়েছে',
      'আপনার সমস্ত হিসাবের ডেটা ক্লিপবোর্ডে কপি হয়েছে। এটি নিরাপদ স্থানে সংরক্ষণ করতে পারেন।',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.teal.shade800,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  // Export and share full backup file to WhatsApp, Drive, or Files
  Future<void> shareBackupFile() async {
    try {
      final json = StorageService.instance.exportBackupJson();
      final bytes = utf8.encode(json);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filename = 'businessbro_backup_$timestamp.json';

      await Printing.sharePdf(bytes: bytes, filename: filename);
    } catch (e) {
      Get.snackbar(
        'ত্রুটি',
        'ফাইল শেয়ার করতে সমস্যা হয়েছে: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Restore from user-provided JSON
  Future<void> restoreFromJson(String json) async {
    final success = await StorageService.instance.restoreFromBackupJson(json);
    if (success) {
      // Sync into SQLite tables
      final storage = StorageService.instance;
      final db = DatabaseService.instance;
      for (var p in storage.getPeople()) {
        await db.insertPerson(p);
      }
      for (var tx in storage.getTransactions()) {
        await db.insertTransaction(tx);
      }
      for (var inv in storage.getInvoices()) {
        await db.insertInvoice(inv);
      }
      for (var exp in storage.getTripExpenses()) {
        await db.insertTripExpense(exp);
      }
      await db.saveBusinessProfile(storage.getBusinessProfile());

      refreshLocalStats();
      if (Get.isRegistered<PeopleController>()) {
        PeopleController.instance.loadPeople();
      }
      if (Get.isRegistered<LedgerController>()) {
        LedgerController.instance.loadLedgerData();
      }
      Get.snackbar(
        'রিস্টোর সফল হয়েছে',
        'ডেটা সফলভাবে উদ্ধার ও রিস্টোর করা হয়েছে।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade800,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'রিস্টোর ব্যর্থ হয়েছে',
        'ভুল ফরম্যাট বা অবৈধ ডেটা। সঠিক ব্যাকআপ কোড দিন।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade800,
        colorText: Colors.white,
      );
    }
  }
}
