import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/data/models/business_profile_model.dart';
import 'package:finalcial_management/data/services/storage_service.dart';
import 'package:finalcial_management/data/services/database_service.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';

class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _businessNameController;
  late final TextEditingController _proprietorNameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _taglineController;
  late final TextEditingController _bkashController;
  late final TextEditingController _nagadController;
  late final TextEditingController _bankDetailsController;

  @override
  void initState() {
    super.initState();
    final profile = StorageService.instance.getBusinessProfile();
    _businessNameController = TextEditingController(text: profile.businessName);
    _proprietorNameController = TextEditingController(
      text: profile.proprietorName,
    );
    _phoneController = TextEditingController(text: profile.phone);
    _addressController = TextEditingController(text: profile.address);
    _taglineController = TextEditingController(text: profile.tagline);
    _bkashController = TextEditingController(text: profile.bkashNumber);
    _nagadController = TextEditingController(text: profile.nagadNumber);
    _bankDetailsController = TextEditingController(text: profile.bankDetails);
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _proprietorNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _taglineController.dispose();
    _bkashController.dispose();
    _nagadController.dispose();
    _bankDetailsController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final updatedProfile = BusinessProfileModel(
        businessName: _businessNameController.text.trim(),
        proprietorName: _proprietorNameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        tagline: _taglineController.text.trim(),
        bkashNumber: _bkashController.text.trim(),
        nagadNumber: _nagadController.text.trim(),
        bankDetails: _bankDetailsController.text.trim(),
      );

      await DatabaseService.instance.saveBusinessProfile(updatedProfile);
      await StorageService.instance.saveBusinessProfile(updatedProfile);

      Get.back();
      Get.snackbar(
        'success'.tr,
        'save_profile_btn'.tr,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: UColors.profitGreen,
        colorText: Colors.white,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'profile_screen_title'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Live Memo Header Preview Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isLight
                      ? Colors.grey.shade100
                      : const Color(0xFF161822),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isLight ? Colors.grey.shade300 : UColors.borderDark,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'profile_preview_card'.tr,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _businessNameController.text.isEmpty
                          ? 'মেসার্স সততা এন্টারপ্রাইজ'
                          : _businessNameController.text,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: UColors.profitGreen,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _taglineController.text.isEmpty
                          ? 'বালু, পাথর ও নির্মাণ সামগ্রী সরবরাহকারী'
                          : _taglineController.text,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${'proprietor_name_label'.tr}: ${_proprietorNameController.text.isEmpty ? 'মোঃ রফিকুল ইসলাম' : _proprietorNameController.text} · ${'phone'.tr}: ${_phoneController.text.isEmpty ? '০১৭১১-০০০০০০' : _phoneController.text}',
                      style: const TextStyle(fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Business Name Input
              TextFormField(
                controller: _businessNameController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'business_name_label'.tr,
                  hintText: 'business_name_hint'.tr,
                  prefixIcon: const Icon(Iconsax.shop, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => v!.isEmpty ? 'business_name_label'.tr : null,
              ),
              const SizedBox(height: 16),

              // Proprietor Name Input
              TextFormField(
                controller: _proprietorNameController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'proprietor_name_label'.tr,
                  hintText: 'proprietor_name_hint'.tr,
                  prefixIcon: const Icon(Iconsax.user, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) =>
                    v!.isEmpty ? 'proprietor_name_label'.tr : null,
              ),
              const SizedBox(height: 16),

              // Phone Number Input
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'phone'.tr,
                  hintText: 'যেমন: ০১৭১১-০০০০০০',
                  prefixIcon: const Icon(Iconsax.call, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => v!.isEmpty ? 'phone'.tr : null,
              ),
              const SizedBox(height: 16),

              // Address Input
              TextFormField(
                controller: _addressController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'address'.tr,
                  hintText: 'যেমন: মেঘনা ঘাট / সিলেট সদর',
                  prefixIcon: const Icon(Iconsax.location, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => v!.isEmpty ? 'address'.tr : null,
              ),
              const SizedBox(height: 16),

              // Business Tagline / Description
              TextFormField(
                controller: _taglineController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'tagline_label'.tr,
                  hintText: 'tagline_hint'.tr,
                  prefixIcon: const Icon(Iconsax.document_text, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // --- Payment Accounts for Due Collection & WhatsApp Reminders ---
              Row(
                children: [
                  const Icon(
                    Iconsax.card,
                    size: 18,
                    color: UColors.profitGreen,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'payment_accounts_header'.tr,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: UColors.profitGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'payment_accounts_desc'.tr,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 14),

              // bKash Number
              TextFormField(
                controller: _bkashController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'bkash_label'.tr,
                  hintText: '017XXXXXXXX',
                  prefixIcon: const Icon(
                    Iconsax.mobile,
                    size: 20,
                    color: Color(0xFFE2136E),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Nagad Number
              TextFormField(
                controller: _nagadController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'nagad_label'.tr,
                  hintText: '018XXXXXXXX',
                  prefixIcon: const Icon(
                    Iconsax.mobile,
                    size: 20,
                    color: Color(0xFFF7941D),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Bank Account Details
              TextFormField(
                controller: _bankDetailsController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'bank_details_label'.tr,
                  hintText: 'bank_details_hint'.tr,
                  prefixIcon: const Icon(
                    Iconsax.bank,
                    size: 20,
                    color: UColors.accentBlue,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: UColors.profitGreen,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _saveProfile,
                  icon: const Icon(Iconsax.tick_circle, color: Colors.white),
                  label: Text(
                    'save_profile_btn'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
