import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get/get.dart';
import '../../../data/models/person_model.dart';
import '../../../data/repositories/people_repository.dart';
import '../../../utils/helpers/contact_helper.dart';
import '../../../utils/constraints/u_colors.dart';

class PeopleController extends GetxController {
  static PeopleController get instance => Get.find();

  final PeopleRepository repository;
  PeopleController({PeopleRepository? repo}) : repository = repo ?? PeopleRepositoryImpl();

  final searchController = TextEditingController();
  RxString searchQuery = ''.obs;

  RxString selectedTab = 'all'.obs;
  RxString selectedFilter = 'all'.obs;

  final RxList<PersonModel> peopleList = <PersonModel>[].obs;
  final RxList<PersonModel> dbPeopleList = <PersonModel>[].obs;
  final RxBool isLoadingContacts = false.obs;
  final RxBool hasContactPermission = true.obs;
  final RxInt totalPhoneContactsCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadPeople();
  }

  /// Loads both local SQLite database accounts and device phonebook contacts
  Future<void> loadPeople() async {
    await loadPhoneAndDbContacts();
  }

  /// Fetches all contacts from device phonebook and merges with database accounts
  Future<void> loadPhoneAndDbContacts({bool requestPermission = true}) async {
    isLoadingContacts.value = true;
    try {
      // 1. Fetch all local SQLite registered accounts
      final List<PersonModel> localDbPeople = repository.getAllPeople();
      dbPeopleList.value = localDbPeople;

      // 2. Request phonebook permission
      bool permissionGranted = false;
      try {
        permissionGranted = await FlutterContacts.requestPermission(readonly: true);
        hasContactPermission.value = permissionGranted;
      } catch (_) {
        hasContactPermission.value = false;
      }

      final List<PersonModel> mergedList = [...localDbPeople];

      if (permissionGranted) {
        // 3. Load all contacts from device native phonebook
        final List<Contact> deviceContacts = await FlutterContacts.getContacts(
          withProperties: true,
          withPhoto: false,
        );

        totalPhoneContactsCount.value = deviceContacts.length;

        // Build set of existing normalized phone numbers and lowercased names
        final Set<String> existingPhones = localDbPeople
            .map((p) => _normalizePhone(p.phone))
            .where((p) => p.isNotEmpty)
            .toSet();

        final Set<String> existingNames = localDbPeople
            .map((p) => p.name.trim().toLowerCase())
            .toSet();

        // 4. Merge non-duplicate device contacts into directory
        for (var contact in deviceContacts) {
          final String rawName = contact.displayName.trim();
          if (rawName.isEmpty && contact.phones.isEmpty) continue;

          String rawPhone = '';
          if (contact.phones.isNotEmpty) {
            final mobile = contact.phones.firstWhereOrNull((p) => p.label == PhoneLabel.mobile);
            rawPhone = mobile?.number ?? contact.phones.first.number;
          }
          final String cleanPhone = rawPhone.replaceAll(RegExp(r'[\s\-\(\)]'), '').trim();
          final String normPhone = _normalizePhone(cleanPhone);

          // Check if already registered in SQLite accounts or previously encountered in phonebook
          bool isDuplicate = false;
          if (normPhone.isNotEmpty) {
            isDuplicate = existingPhones.contains(normPhone);
          } else if (rawName.isNotEmpty) {
            isDuplicate = existingNames.contains(rawName.toLowerCase());
          }

          if (!isDuplicate) {
            if (normPhone.isNotEmpty) existingPhones.add(normPhone);
            if (rawName.isNotEmpty) existingNames.add(rawName.toLowerCase());

            final displayName = rawName.isNotEmpty ? rawName : (cleanPhone.isNotEmpty ? cleanPhone : 'নামবিহীন');
            mergedList.add(
              PersonModel(
                id: 'phone_${contact.id}',
                name: displayName,
                phone: cleanPhone,
                projectOrRole: 'ফোনবুক কন্টাক্ট',
                dueOrAdvanceAmount: 0.0,
                type: PersonType.client,
                isNew: false,
              ),
            );
          }
        }
      }

      peopleList.value = mergedList;
    } catch (e) {
      // Fallback to SQLite DB records
      peopleList.value = repository.getAllPeople();
    } finally {
      isLoadingContacts.value = false;
    }
  }

  /// Normalizes phone number for deduplication (removes country codes and non-digits)
  String _normalizePhone(String phone) {
    String clean = phone.replaceAll(RegExp(r'[^\d]'), '');
    if (clean.startsWith('880')) {
      clean = clean.substring(2);
    }
    if (clean.length > 10) {
      clean = clean.substring(clean.length - 10);
    }
    return clean;
  }

  Future<void> addClient(String name, String project, double dueAmount, {String phone = ''}) async {
    final client = PersonModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
      projectOrRole: project,
      dueOrAdvanceAmount: dueAmount,
      type: PersonType.client,
      isNew: true,
    );
    await repository.addPerson(client);
    await loadPhoneAndDbContacts();
  }

  /// Imports a contact directly from phonebook and creates a client in 1-click
  Future<PersonModel?> importClientFromPhonebook({double initialDue = 0.0, String defaultProject = 'সাধারণ কাস্টমার'}) async {
    final picked = await ContactHelper.pickContact();
    if (picked != null && picked.name.isNotEmpty) {
      final client = PersonModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: picked.name,
        phone: picked.phone,
        projectOrRole: defaultProject,
        dueOrAdvanceAmount: initialDue,
        type: PersonType.client,
        isNew: true,
      );
      await repository.addPerson(client);
      await loadPhoneAndDbContacts();
      Get.snackbar(
        'কাস্টমার যুক্ত হয়েছে',
        '${picked.name} সফলভাবে কাস্টমার তালিকায় যুক্ত হয়েছে।',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: UColors.profitGreen,
        colorText: Colors.white,
      );
      return client;
    }
    return null;
  }

  Future<void> addEmployee(String name, String role, String truckNumber, String phone, int advanceAmount) async {
    final employee = PersonModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      phone: phone,
      projectOrRole: role,
      assignedTruckNumber: truckNumber,
      dueOrAdvanceAmount: advanceAmount.toDouble(),
      type: PersonType.employee,
      isNew: true,
    );
    await repository.addPerson(employee);
    await loadPhoneAndDbContacts();
  }

  List<PersonModel> get filteredPeople {
    return peopleList.where((person) {
      final query = searchQuery.value.toLowerCase().trim();
      final matchesSearch = query.isEmpty ||
          person.name.toLowerCase().contains(query) ||
          person.phone.toLowerCase().contains(query) ||
          person.displaySubtitle.toLowerCase().contains(query);

      bool matchesTab = true;
      if (selectedTab.value == 'clients') {
        matchesTab = person.type == PersonType.client;
      }
      if (selectedTab.value == 'employees') {
        matchesTab = person.type == PersonType.employee;
      }

      bool matchesChip = true;
      if (selectedFilter.value == 'due') matchesChip = person.dueOrAdvanceAmount > 0;
      if (selectedFilter.value == 'clear') matchesChip = person.dueOrAdvanceAmount == 0;
      if (selectedFilter.value == 'new') matchesChip = person.isNew == true;

      return matchesSearch && matchesTab && matchesChip;
    }).toList();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
  }

  void changeTab(String tab) {
    selectedTab.value = tab;
  }

  void changeFilter(String filter) {
    selectedFilter.value = filter;
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
