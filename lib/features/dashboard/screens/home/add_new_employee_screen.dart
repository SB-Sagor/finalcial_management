import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/utils/helpers/contact_helper.dart';
import '../../../people/controllers/people_controller.dart';

class AddNewEmployeeScreen extends StatefulWidget {
  const AddNewEmployeeScreen({super.key});

  @override
  State<AddNewEmployeeScreen> createState() => _AddNewEmployeeScreenState();
}

class _AddNewEmployeeScreenState extends State<AddNewEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _roleController = TextEditingController();
  final _truckNumberController = TextEditingController();
  final _advanceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _roleController.dispose();
    _truckNumberController.dispose();
    _advanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'add_new_staff'.tr,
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
              const SizedBox(height: 10),

              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'staff_name'.tr,
                  prefixIcon: const Icon(Iconsax.user, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'staff_name'.tr : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'phone'.tr,
                  prefixIcon: const Icon(Iconsax.call, size: 20),
                  suffixIcon: IconButton(
                    icon: const Icon(Iconsax.book, color: UColors.purple),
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'phone'.tr : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _roleController,
                decoration: InputDecoration(
                  labelText: 'staff_role'.tr,
                  prefixIcon: const Icon(Iconsax.briefcase, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) =>
                    value!.isEmpty ? 'staff_role'.tr : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _truckNumberController,
                decoration: InputDecoration(
                  labelText: 'assigned_truck'.tr,
                  prefixIcon: const Icon(Iconsax.truck_fast, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'e.g., DHAKA-METRO-T-1234',
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _advanceController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'advance_salary'.tr,
                  prefixIcon: const Icon(Iconsax.money_3, size: 20),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: '0',
                ),
              ),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: UColors.purple,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final peopleController = Get.find<PeopleController>();

                      final int advance =
                          int.tryParse(_advanceController.text.trim()) ?? 0;

                      peopleController.addEmployee(
                        _nameController.text.trim(),
                        _roleController.text.trim(),
                        _truckNumberController.text.trim(),
                        _phoneController.text.trim(),
                        advance,
                      );

                      Navigator.pop(context);
                    }
                  },
                  icon: const Icon(Iconsax.user_add, color: Colors.white),
                  label: Text(
                    'save_staff_btn'.tr,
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
