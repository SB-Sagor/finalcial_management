import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';

class ContactPickResult {
  final String name;
  final String phone;

  ContactPickResult({required this.name, required this.phone});
}

class ContactHelper {
  ContactHelper._();

  /// Opens the native device contact picker and extracts sanitized name & phone
  static Future<ContactPickResult?> pickContact() async {
    try {
      // 1. Request read-only contact permission
      final bool permissionGranted = await FlutterContacts.requestPermission(
        readonly: true,
      );

      if (!permissionGranted) {
        Get.snackbar(
          'অনুমতি প্রয়োজন',
          'ফোনবুক থেকে কন্টাক্ট নির্বাচন করতে কন্টাক্ট পারমিশন প্রয়োজন।',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return null;
      }

      // 2. Open native system contact picker
      final Contact? contact = await FlutterContacts.openExternalPick();

      if (contact == null) return null;

      final String name = contact.displayName.trim();

      // Extract and sanitize primary phone number
      String phone = '';
      if (contact.phones.isNotEmpty) {
        phone = contact.phones.first.number
            .replaceAll(
              RegExp(r'[\s\-\(\)]'),
              '',
            ) // Remove whitespace, dashes, parens
            .trim();
      }

      return ContactPickResult(name: name, phone: phone);
    } catch (e) {
      Get.snackbar(
        'ত্রুটি',
        'কন্টাক্ট লোড করতে সমস্যা হয়েছে: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return null;
    }
  }

  /// Saves a client or contact directly into the phone's native address book
  static Future<bool> saveContactToDevice({
    required String name,
    required String phone,
    String? organization,
  }) async {
    try {
      final bool permissionGranted = await FlutterContacts.requestPermission(
        readonly: false,
      );

      if (!permissionGranted) {
        Get.snackbar(
          'অনুমতি প্রয়োজন',
          'ফোনে কন্টাক্ট সেভ করতে কন্টাক্ট পারমিশন প্রয়োজন।',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return false;
      }

      final newContact = Contact()
        ..name.first = name
        ..phones = phone.isNotEmpty ? [Phone(phone)] : [];

      if (organization != null && organization.isNotEmpty) {
        newContact.organizations = [Organization(company: organization)];
      }

      await newContact.insert();

      Get.snackbar(
        'কন্টাক্ট সেভ হয়েছে',
        '$name আপনার মোবাইলের ফোনবুকে সংরক্ষিত হয়েছে।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade800,
        colorText: Colors.white,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'ত্রুটি',
        'ফোনে কন্টাক্ট সেভ করতে সমস্যা হয়েছে: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
  }
}
