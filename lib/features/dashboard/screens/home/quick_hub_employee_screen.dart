import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/data/models/person_model.dart';
import 'package:finalcial_management/data/models/transaction_model.dart';
import 'package:finalcial_management/data/services/database_service.dart';
import '../../../dashboard/screens/reports/controllers/ledger_controller.dart';
import '../../../expenses/screens/add_trip_expense_screen.dart';
import '../../../expenses/screens/fleet_vehicle_ledger_screen.dart';
import '../../../people/controllers/people_controller.dart';
import '../../../people/screens/widgets/search_input_field.dart';
import 'add_new_employee_screen.dart';

class QuickHubEmployeeScreen extends StatelessWidget {
  const QuickHubEmployeeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final controller = Get.put(PeopleController());
    controller.changeTab('employees');

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'staff_hub_title'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.truck_fast, color: UColors.purple),
            tooltip: 'report_fleet_title'.tr,
            onPressed: () => Get.to(() => const FleetVehicleLedgerScreen()),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            USearchInputField(
              onChanged: (value) => controller.onSearchChanged(value),
              controller: controller.searchController,
              hintText: 'search_hint'.tr,
              margin: EdgeInsets.zero,
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () => Get.to(() => const FleetVehicleLedgerScreen()),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: UColors.purple.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: UColors.purple.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: UColors.purple.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Iconsax.truck_fast,
                        color: UColors.purple,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'report_fleet_title'.tr,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: UColors.purple,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'report_fleet_desc'.tr,
                            style: TextStyle(
                              fontSize: 11,
                              color: isLight ? Colors.black54 : Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: UColors.purple,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(
                () => ListView.builder(
                  itemCount: controller.filteredPeople.length,
                  // itemCount: employeesList.length,
                  itemBuilder: (context, index) {
                    // final staff = employeesList[index];
                    final staff = controller.filteredPeople[index];
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: isLight
                              ? Colors.grey.shade200
                              : UColors.borderDark,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                radius: 24,
                                backgroundColor: UColors.purple.withValues(
                                  alpha: 0.1,
                                ),
                                child: Text(
                                  staff['initials']?.toString() ?? "EM",
                                  style: const TextStyle(
                                    color: UColors.purple,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Row(
                                children: [
                                  Text(
                                    staff['name']?.toString() ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color:
                                          (staff['status'] ?? 'Present') ==
                                              'Present'
                                          ? UColors.profitGreen.withValues(
                                              alpha: 0.1,
                                            )
                                          : Colors.red.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      staff['status']?.toString() ?? 'Present',
                                      style: TextStyle(
                                        fontSize: 9,
                                        color:
                                            (staff['status'] ?? 'Present') ==
                                                'Present'
                                            ? UColors.profitGreen
                                            : Colors.red,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Text(
                                staff['sub']?.toString() ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'advance_salary'.tr,
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  Text(
                                    '৳${(staff['due'] as num?)?.toInt() ?? 0}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: UColors.accentGold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Divider(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      side: const BorderSide(
                                        color: UColors.accentGold,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: () => _showAdvanceAndSalarySheet(context, staff, controller),
                                    icon: const Icon(
                                      Iconsax.money_send,
                                      size: 16,
                                      color: UColors.accentGold,
                                    ),
                                    label: Text(
                                      'advance_salary'.tr,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: UColors.accentGold,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: UColors.purple,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: () => Get.to(
                                      () => const AddTripExpenseScreen(),
                                    ),
                                    icon: const Icon(
                                      Iconsax.truck_fast,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                    label: Text(
                                      'new_trip_btn'.tr,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: UColors.profitGreen,
        onPressed: () => Get.to(() => const AddNewEmployeeScreen()),
        icon: const Icon(Iconsax.user_add, color: Colors.white),
        label: Text(
          'add_new_staff'.tr,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showAdvanceAndSalarySheet(BuildContext context, PersonModel staff, PeopleController peopleController) {
    int selectedTab = 0; // 0 = Give Advance, 1 = Settle Salary
    final advanceAmountController = TextEditingController();
    final advanceNoteController = TextEditingController();
    final salaryBaseController = TextEditingController();
    String paymentMethod = 'Cash';

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          final isLight = Theme.of(context).brightness == Brightness.light;
          final double currentAdvance = staff.dueOrAdvanceAmount;
          final double baseSalary = double.tryParse(salaryBaseController.text.trim()) ?? 0.0;
          final double netPayable = (baseSalary - currentAdvance).clamp(0.0, double.infinity);

          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            staff.name,
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${staff.displaySubtitle} · বর্তমান অগ্রিম: ৳${currentAdvance.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 12, color: UColors.accentGold, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Tab Switcher
                  Container(
                    decoration: BoxDecoration(
                      color: isLight ? Colors.grey.shade200 : const Color(0xFF1E202B),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => selectedTab = 0),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selectedTab == 0 ? UColors.accentGold : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'অগ্রিম প্রদান',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: selectedTab == 0 ? Colors.black : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: () => setState(() => selectedTab = 1),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selectedTab == 1 ? UColors.profitGreen : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'বেতন নিষ্পত্তি',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: selectedTab == 1 ? Colors.white : Colors.grey,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (selectedTab == 0) ...[
                    // Tab 1: Advance
                    TextField(
                      controller: advanceAmountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: 'অগ্রিম টাকার পরিমাণ (৳)',
                        hintText: '৳০.০০',
                        prefixIcon: const Icon(Iconsax.money_send, size: 20, color: UColors.accentGold),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: advanceNoteController,
                      decoration: InputDecoration(
                        labelText: 'অগ্রিমের কারণ বা ট্রিপ নোট',
                        hintText: 'যেমন: খোরাকি / ঢাকা ট্রিপ অগ্রিম',
                        prefixIcon: const Icon(Iconsax.note_text, size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: ['Cash', 'bKash'].map((m) {
                        final isSel = paymentMethod == m;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(m == 'Cash' ? 'ক্যাশ' : 'বিকাশ'),
                            selected: isSel,
                            selectedColor: UColors.accentGold.withValues(alpha: 0.2),
                            onSelected: (val) {
                              if (val) setState(() => paymentMethod = m);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UColors.accentGold,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          final amt = double.tryParse(advanceAmountController.text.trim()) ?? 0.0;
                          if (amt <= 0) {
                            Get.snackbar('সতর্কবার্তা', 'সঠিক টাকার পরিমাণ দিন',
                                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange, colorText: Colors.white);
                            return;
                          }

                          final newDue = currentAdvance + amt;
                          await DatabaseService.instance.updatePersonDue(staff.id, newDue);

                          final tx = TransactionModel(
                            id: 'ADV-${DateTime.now().millisecondsSinceEpoch}',
                            title: '${staff.name} (অগ্রিম প্রদান)',
                            type: TransactionType.cashOut,
                            category: 'কর্মচারী অগ্রিম',
                            amount: amt,
                            paymentMethod: paymentMethod,
                            personId: staff.id,
                            note: advanceNoteController.text.trim(),
                          );
                          await DatabaseService.instance.insertTransaction(tx);
                          Get.find<LedgerController>().loadLedgerData();
                          await peopleController.loadPhoneAndDbContacts();

                          Get.back();
                          Get.snackbar(
                            'সফল',
                            '${staff.name}-কে ৳${amt.toStringAsFixed(0)} অগ্রিম প্রদান করা হয়েছে',
                            backgroundColor: UColors.profitGreen,
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                        icon: const Icon(Iconsax.tick_circle, color: Colors.black),
                        label: const Text('অগ্রিম সংরক্ষণ করুন', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ] else ...[
                    // Tab 2: Salary Settlement
                    TextField(
                      controller: salaryBaseController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: 'মূল মাসিক বেতন (৳)',
                        hintText: 'যেমন: ১৫০০০',
                        prefixIcon: const Icon(Iconsax.wallet_3, size: 20, color: UColors.profitGreen),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 14),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isLight ? Colors.grey.shade100 : const Color(0xFF161822),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('মোট নির্ধারিত বেতন:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              Text('৳${baseSalary.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('পূর্বের অগ্রিম কর্তন:', style: TextStyle(fontSize: 12, color: UColors.lossRed)),
                              Text('- ৳${currentAdvance.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: UColors.lossRed)),
                            ],
                          ),
                          const Divider(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('প্রদেয় নিট বেতন:', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                              Text('৳${netPayable.toStringAsFixed(0)}',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: UColors.profitGreen)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: ['Cash', 'bKash', 'Bank'].map((m) {
                        final isSel = paymentMethod == m;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(m == 'Cash' ? 'ক্যাশ' : (m == 'bKash' ? 'বিকাশ' : 'ব্যাংক')),
                            selected: isSel,
                            selectedColor: UColors.profitGreen.withValues(alpha: 0.2),
                            onSelected: (val) {
                              if (val) setState(() => paymentMethod = m);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UColors.profitGreen,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          if (baseSalary <= 0) {
                            Get.snackbar('সতর্কবার্তা', 'নির্ধারিত মূল বেতন লিখুন',
                                snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange, colorText: Colors.white);
                            return;
                          }

                          await DatabaseService.instance.updatePersonDue(staff.id, 0.0);

                          final tx = TransactionModel(
                            id: 'SAL-${DateTime.now().millisecondsSinceEpoch}',
                            title: '${staff.name} (মাসিক বেতন নিষ্পত্তি)',
                            type: TransactionType.cashOut,
                            category: 'কর্মচারী বেতন',
                            amount: netPayable,
                            paymentMethod: paymentMethod,
                            personId: staff.id,
                            note: 'মূল বেতন: ৳${baseSalary.toStringAsFixed(0)} (অগ্রিম কর্তন: ৳${currentAdvance.toStringAsFixed(0)})',
                          );
                          await DatabaseService.instance.insertTransaction(tx);
                          Get.find<LedgerController>().loadLedgerData();
                          await peopleController.loadPhoneAndDbContacts();

                          Get.back();
                          Get.snackbar(
                            'সফল',
                            '${staff.name}-এর বেতন সফলভাবে নিষ্পত্তি করা হয়েছে',
                            backgroundColor: UColors.profitGreen,
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                        icon: const Icon(Iconsax.tick_circle, color: Colors.white),
                        label: const Text('বেতন নিষ্পত্তি সম্পন্ন করুন', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }
}
