import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../utils/constraints/u_colors.dart';
import '../../bills/screens/widgets/invoice_text_field.dart'; // Reused textfield widget from invoice module
import '../controllers/trip_expense_controller.dart';
import 'widgets/payment_method_selector.dart';

class AddTripExpenseScreen extends StatelessWidget {
  const AddTripExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TripExpenseController());
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text('add_trip_expense_title'.tr),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UInvoiceTextField(
                      label: 'truck_number_label'.tr,
                      hint: 'truck_number_hint'.tr,
                      controller: controller.vehicleNumberController,
                      prefixIcon: Iconsax.truck,
                    ),
                    const SizedBox(height: 16),

                    UInvoiceTextField(
                      label: 'driver_name_label'.tr,
                      hint: 'driver_name_hint'.tr,
                      controller: controller.driverNameController,
                      prefixIcon: Iconsax.user,
                    ),
                    const SizedBox(height: 16),

                    UInvoiceTextField(
                      label: 'fuel_cost_label'.tr,
                      hint: '৳ ০.০০',
                      controller: controller.fuelExpenseController,
                      keyboardType: TextInputType.number,
                      prefixIcon: Iconsax.gas_station,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'toll_cost_label'.tr,
                            hint: '৳ ০.০০',
                            controller: controller.tollExpenseController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.ticket,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'other_cost_label'.tr,
                            hint: '৳ ০.০০',
                            controller: controller.otherExpenseController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.computing,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    Obx(() => UPaymentMethodSelector(
                      selectedMethod: controller.selectedPaymentMethod.value,
                      onMethodSelected: (method) => controller.updatePaymentMethod(method),
                    )),
                  ],
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: const BorderRadius.only(topRight: Radius.circular(16), topLeft: Radius.circular(16)),
                border: Border(top: BorderSide(color: isLight ? Colors.grey.shade200 : UColors.borderDark)),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${'total_expense'.tr}:', style: const TextStyle(color: UColors.textSecondaryDark, fontSize: 14)),
                        Obx(() => Text('৳ ${controller.totalTripExpense.value.toStringAsFixed(2)}',
                            style: const TextStyle(color: UColors.lossRed, fontSize: 16, fontWeight: FontWeight.bold))),
                      ],
                    ),
                    const SizedBox(height: 16),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UColors.lossRed, // Brand red theme for expenses
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () async {
                          final success = await controller.saveExpense();
                          if (success) {
                            Get.back();
                            Get.snackbar(
                              'success'.tr,
                              'save_expense_btn'.tr,
                              snackPosition: SnackPosition.BOTTOM,
                              backgroundColor: UColors.profitGreen,
                              colorText: Colors.white,
                            );
                          }
                        },
                        child: Text('save_expense_btn'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}