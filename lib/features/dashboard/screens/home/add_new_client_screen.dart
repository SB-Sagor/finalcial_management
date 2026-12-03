import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/utils/helpers/contact_helper.dart';
import '../../../people/controllers/people_controller.dart';

class AddNewClientScreen extends StatefulWidget {
  const AddNewClientScreen({super.key});

  @override
  State<AddNewClientScreen> createState() => _AddNewClientScreenState();
}

class _AddNewClientScreenState extends State<AddNewClientScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _projectController = TextEditingController();
  final _initialDueController = TextEditingController();
  bool _saveToPhoneContacts = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _projectController.dispose();
    _initialDueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('add_new_client'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Fast Import Banner from Phone Contacts
              InkWell(
                onTap: () async {
                  final result = await ContactHelper.pickContact();
                  if (result != null) {
                    if (result.name.isNotEmpty) {
                      _nameController.text = result.name;
                    }
                    if (result.phone.isNotEmpty) {
                      _phoneController.text = result.phone;
                    }
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: UColors.profitGreen.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: UColors.profitGreen.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 18,
                        backgroundColor: UColors.profitGreen,
                        child: Icon(Iconsax.book, color: Colors.white, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'import_from_phonebook'.tr,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: UColors.profitGreen),
                            ),
                            Text(
                              'import_from_phonebook_subtitle'.tr,
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: UColors.profitGreen),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Client Name Input
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'client_or_company_name'.tr,
                  prefixIcon: const Icon(Iconsax.user, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value!.isEmpty ? 'client_or_company_name'.tr : null,
              ),
              const SizedBox(height: 16),

              // Phone Number Input
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'phone'.tr,
                  prefixIcon: const Icon(Iconsax.call, size: 20),
                  suffixIcon: IconButton(
                    icon: const Icon(Iconsax.book, color: UColors.profitGreen),
                    tooltip: 'import_from_phonebook'.tr,
                    onPressed: () async {
                      final result = await ContactHelper.pickContact();
                      if (result != null) {
                        if (_nameController.text.trim().isEmpty && result.name.isNotEmpty) {
                          _nameController.text = result.name;
                        }
                        if (result.phone.isNotEmpty) {
                          _phoneController.text = result.phone;
                        }
                      }
                    },
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) => value!.isEmpty ? 'phone'.tr : null,
              ),
              const SizedBox(height: 16),

              // Project / Site Location Input
              TextFormField(
                controller: _projectController,
                decoration: InputDecoration(
                  labelText: 'site_project_name'.tr,
                  prefixIcon: const Icon(Iconsax.location, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),

              // Initial Due Amount Input
              TextFormField(
                controller: _initialDueController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'previous_due'.tr,
                  prefixIcon: const Icon(Iconsax.money_3, size: 20),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  hintText: '0.00',
                ),
              ),
              const SizedBox(height: 20),

              // Two-Way Sync Option (Save into Phone Native Phonebook)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('save_to_phone_contacts'.tr, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          Text('save_to_phone_contacts_desc'.tr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ),
                    Switch(
                      value: _saveToPhoneContacts,
                      activeThumbColor: UColors.profitGreen,
                      onChanged: (val) => setState(() => _saveToPhoneContacts = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Save Client Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: UColors.profitGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final double due = double.tryParse(_initialDueController.text.trim()) ?? 0.0;
                      final name = _nameController.text.trim();
                      final phone = _phoneController.text.trim();
                      final project = _projectController.text.trim().isEmpty ? 'client_hub_title'.tr : _projectController.text.trim();

                      // If two-way sync is active, also save to phone native address book
                      if (_saveToPhoneContacts && phone.isNotEmpty) {
                        await ContactHelper.saveContactToDevice(
                          name: name,
                          phone: phone,
                          organization: project,
                        );
                      }

                      final peopleController = Get.find<PeopleController>();
                      await peopleController.addClient(
                        name,
                        project,
                        due,
                        phone: phone,
                      );

                      Get.back();
                      Get.snackbar(
                        'success'.tr,
                        '$name - ${'save_client_btn'.tr}',
                        snackPosition: SnackPosition.BOTTOM,
                        backgroundColor: UColors.profitGreen,
                        colorText: Colors.white,
                      );
                    }
                  },
                  icon: const Icon(Iconsax.user_add, color: Colors.white),
                  label: Text('save_client_btn'.tr, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
