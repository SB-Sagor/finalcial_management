import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/data/models/person_model.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/utils/helpers/contact_helper.dart';
import '../controllers/invoice_controller.dart';
import 'invoice_preview_screen.dart';
import 'widgets/invoice_text_field.dart';

class CreateInvoiceScreen extends StatefulWidget {
  const CreateInvoiceScreen({super.key});

  @override
  State<CreateInvoiceScreen> createState() => _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends State<CreateInvoiceScreen> {
  final InvoiceController controller = Get.put(InvoiceController());
  bool _isCftCalculatorMode = true;
  List<PersonModel> _matchingClients = [];

  final _lenFtController = TextEditingController();
  final _lenInController = TextEditingController();
  final _widFtController = TextEditingController();
  final _widInController = TextEditingController();
  final _hgtFtController = TextEditingController();
  final _hgtInController = TextEditingController();

  final List<String> _quickMaterials = [
    'সিলেট ভিটি বালু (0.5 FM)',
    'সিলেট লাল বালু (প্লাস্টার)',
    'পাথর কুচি ৩/৪ ডাউন',
    'বোল্ডার পাথর',
    '১ম শ্রেণির ইট',
    'রড ৬০-গ্রেড',
    'সিমেন্ট',
    'মাটি ভরাট',
  ];

  @override
  void initState() {
    super.initState();
    controller.resetForm();
    if (Get.arguments != null && Get.arguments is String) {
      controller.onClientSelected(Get.arguments as String);
    }
  }

  void _calculateCft() {
    final double lenFt = double.tryParse(_lenFtController.text.trim()) ?? 0;
    final double lenIn = double.tryParse(_lenInController.text.trim()) ?? 0;
    final double widFt = double.tryParse(_widFtController.text.trim()) ?? 0;
    final double widIn = double.tryParse(_widInController.text.trim()) ?? 0;
    final double hgtFt = double.tryParse(_hgtFtController.text.trim()) ?? 0;
    final double hgtIn = double.tryParse(_hgtInController.text.trim()) ?? 0;

    controller.updateCftDetails(
      lFt: lenFt,
      lIn: lenIn,
      wFt: widFt,
      wIn: widIn,
      hFt: hgtFt,
      hIn: hgtIn,
    );
  }

  @override
  void dispose() {
    _lenFtController.dispose();
    _lenInController.dispose();
    _widFtController.dispose();
    _widInController.dispose();
    _hgtFtController.dispose();
    _hgtInController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text('create_invoice_title'.tr),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Get.back(),
        ),
        actions: [
          // Format switcher pill in header
          Obx(() {
            final isEn = controller.memoLanguage.value == 'en';
            return Container(
              margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isEn ? UColors.accentBlue.withValues(alpha: 0.15) : UColors.profitGreen.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isEn ? UColors.accentBlue : UColors.profitGreen, width: 1),
              ),
              child: InkWell(
                onTap: () {
                  controller.setMemoLanguage(isEn ? 'bn' : 'en');
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Iconsax.translate, size: 14, color: isEn ? UColors.accentBlue : UColors.profitGreen),
                    const SizedBox(width: 5),
                    Text(
                      isEn ? 'English Memo' : 'বাংলা মেমো',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isEn ? UColors.accentBlue : UColors.profitGreen,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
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
                    // --- Language Mode Selector Banner ---
                    Obx(() {
                      final isEn = controller.memoLanguage.value == 'en';
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: isLight ? Colors.grey.shade100 : UColors.surfaceDark,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isEn ? 'Invoice Language Format:' : 'চালান মেমোর ভাষা নির্বাচন:',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                            ),
                            Row(
                              children: [
                                _buildLangChoiceChip('bn', 'বাংলা (Bangla)'),
                                const SizedBox(width: 6),
                                _buildLangChoiceChip('en', 'English'),
                              ],
                            ),
                          ],
                        ),
                      );
                    }),

                    // --- Section 1: Customer & Site Details ---
                    _buildSectionHeader(Iconsax.user, 'কাস্টমার ও ডেলিভারি তথ্য (Client Details)'),
                    const SizedBox(height: 10),

                    UInvoiceTextField(
                      label: 'client_name_label'.tr,
                      hint: 'client_name_hint'.tr,
                      controller: controller.clientNameController,
                      prefixIcon: Iconsax.user,
                      onChanged: (val) {
                        controller.onClientSelected(val);
                        setState(() {
                          if (val.trim().isEmpty) {
                            _matchingClients = [];
                          } else {
                            _matchingClients = controller.peopleRepository
                                .getAllPeople()
                                .where((p) =>
                                    p.type == PersonType.client &&
                                    p.name.toLowerCase().contains(val.trim().toLowerCase()) &&
                                    p.name.toLowerCase() != val.trim().toLowerCase())
                                .take(4)
                                .toList();
                          }
                        });
                      },
                      suffixIcon: IconButton(
                        icon: const Icon(Iconsax.book, color: UColors.profitGreen),
                        tooltip: 'import_from_phonebook'.tr,
                        onPressed: () async {
                          final result = await ContactHelper.pickContact();
                          if (result != null && result.name.isNotEmpty) {
                            controller.onClientSelected(result.name, result.phone);
                            setState(() => _matchingClients = []);
                          }
                        },
                      ),
                    ),

                    if (_matchingClients.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: _matchingClients.map((client) {
                          return ActionChip(
                            avatar: const Icon(Iconsax.user, size: 14, color: UColors.profitGreen),
                            label: Text(
                              '${client.name}${client.dueOrAdvanceAmount > 0 ? ' (বকেয়া: ৳${client.dueOrAdvanceAmount.toInt()})' : ''}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            backgroundColor: UColors.profitGreen.withValues(alpha: 0.08),
                            side: BorderSide(color: UColors.profitGreen.withValues(alpha: 0.3)),
                            onPressed: () {
                              controller.onClientSelected(client.name, client.phone);
                              setState(() {
                                _matchingClients = [];
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ],

                    // Customer previous due alert badge
                    Obx(() {
                      if (controller.clientPreviousDue.value > 0) {
                        return Container(
                          margin: const EdgeInsets.only(top: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: UColors.accentGold.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: UColors.accentGold.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Iconsax.warning_2, size: 14, color: UColors.accentGold),
                              const SizedBox(width: 8),
                              Text(
                                '${'previous_due_alert'.tr}: ৳ ${controller.clientPreviousDue.value.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: UColors.accentGold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'client_phone_label'.tr,
                            hint: 'client_phone_hint'.tr,
                            controller: controller.clientPhoneController,
                            prefixIcon: Iconsax.call,
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'delivery_site'.tr,
                            hint: 'delivery_site_hint'.tr,
                            controller: controller.deliverySiteController,
                            prefixIcon: Iconsax.location,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- Section 2: Logistics & Vehicle ---
                    _buildSectionHeader(Iconsax.truck_fast, 'পরিবহন ও গাড়ির তথ্য (Logistics)'),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'truck_no'.tr,
                            hint: 'যেমন: ঢাকা মেট্রো-ট ১১-১২৩৪',
                            controller: controller.truckNumberController,
                            prefixIcon: Iconsax.truck,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'driver_name'.tr,
                            hint: 'যেমন: রহিম মিয়া',
                            controller: controller.driverNameController,
                            prefixIcon: Iconsax.user_tag,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- Section 3: Material Item & Measurements ---
                    _buildSectionHeader(Iconsax.box, 'পণ্যের বিবরণ ও মাপ (Material & Specs)'),
                    const SizedBox(height: 10),

                    // Quick Material Category Chips
                    const Text('দ্রুত পণ্য বাছাই করুন:', style: TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(height: 6),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: _quickMaterials.map((mat) {
                          return GestureDetector(
                            onTap: () {
                              controller.itemNameController.text = mat;
                              if (mat.contains('ইট')) {
                                controller.setUnitType('Pcs');
                                setState(() => _isCftCalculatorMode = false);
                              } else if (mat.contains('সিমেন্ট')) {
                                controller.setUnitType('Bags');
                                setState(() => _isCftCalculatorMode = false);
                              } else if (mat.contains('রড')) {
                                controller.setUnitType('Ton');
                                setState(() => _isCftCalculatorMode = false);
                              } else {
                                controller.setUnitType('CFT');
                                setState(() => _isCftCalculatorMode = true);
                              }
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isLight ? Colors.grey.shade200 : UColors.surfaceDark,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                              ),
                              child: Text(mat, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10),

                    UInvoiceTextField(
                      label: 'item_desc_label'.tr,
                      hint: 'item_desc_hint'.tr,
                      controller: controller.itemNameController,
                      prefixIcon: Iconsax.document_text,
                    ),
                    const SizedBox(height: 12),

                    // Unit Type Selector Pills
                    Row(
                      children: [
                        Text('${'unit_type'.tr}: ', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Obx(() => Row(
                              children: ['CFT', 'Ton', 'Pcs', 'Bags', 'Truck'].map((unit) {
                                final isSelected = controller.selectedUnitType.value == unit;
                                return GestureDetector(
                                  onTap: () {
                                    controller.setUnitType(unit);
                                    setState(() {
                                      _isCftCalculatorMode = (unit == 'CFT');
                                    });
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 6),
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: isSelected ? UColors.profitGreen : (isLight ? Colors.grey.shade100 : UColors.surfaceDark),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Text(
                                      unit,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                        color: isSelected ? Colors.white : Colors.grey,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            )),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 3D CFT Calculator Box
                    if (_isCftCalculatorMode) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: UColors.profitGreen.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: UColors.profitGreen.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Iconsax.ruler, size: 16, color: UColors.profitGreen),
                                    const SizedBox(width: 6),
                                    Text('cft_calc_toggle'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: UColors.profitGreen)),
                                  ],
                                ),
                                Switch.adaptive(
                                  value: _isCftCalculatorMode,
                                  activeTrackColor: UColors.profitGreen,
                                  onChanged: (v) => setState(() => _isCftCalculatorMode = v),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Length, Width, Height Input Rows
                            Row(
                              children: [
                                Expanded(
                                  child: UInvoiceTextField(
                                    label: 'truck_length_ft'.tr,
                                    hint: '০',
                                    controller: _lenFtController,
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Iconsax.ruler,
                                    onChanged: (_) => _calculateCft(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: UInvoiceTextField(
                                    label: 'truck_length_in'.tr,
                                    hint: '০',
                                    controller: _lenInController,
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Iconsax.ruler,
                                    onChanged: (_) => _calculateCft(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: UInvoiceTextField(
                                    label: 'truck_width_ft'.tr,
                                    hint: '০',
                                    controller: _widFtController,
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Iconsax.ruler,
                                    onChanged: (_) => _calculateCft(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: UInvoiceTextField(
                                    label: 'truck_width_in'.tr,
                                    hint: '০',
                                    controller: _widInController,
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Iconsax.ruler,
                                    onChanged: (_) => _calculateCft(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: UInvoiceTextField(
                                    label: 'truck_height_ft'.tr,
                                    hint: '০',
                                    controller: _hgtFtController,
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Iconsax.ruler,
                                    onChanged: (_) => _calculateCft(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: UInvoiceTextField(
                                    label: 'truck_height_in'.tr,
                                    hint: '০',
                                    controller: _hgtInController,
                                    keyboardType: TextInputType.number,
                                    prefixIcon: Iconsax.ruler,
                                    onChanged: (_) => _calculateCft(),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],

                    // --- Section 4: Costing, Fare & Settlement ---
                    _buildSectionHeader(Iconsax.money_3, 'দর, গাড়িভাড়া ও হিসাব (Pricing & Settlement)'),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'rate_label'.tr,
                            hint: '৳ ০.০০',
                            controller: controller.rateController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.money_3,
                            onChanged: (_) => controller.calculateInvoice(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'total_cft_qty'.tr,
                            hint: '০.০০',
                            controller: controller.quantityController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.box,
                            readOnly: _isCftCalculatorMode,
                            onChanged: (_) => controller.calculateInvoice(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'truck_count'.tr,
                            hint: '1',
                            controller: controller.truckCountController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.truck,
                            onChanged: (_) => controller.calculateInvoice(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'truck_fare'.tr,
                            hint: '৳ ০.০০',
                            controller: controller.perTruckFareController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.truck_fast,
                            onChanged: (_) => controller.calculateInvoice(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'unloading_cost'.tr,
                            hint: '৳ ০.০০',
                            controller: controller.unloadingCostController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.user_cirlce_add,
                            onChanged: (_) => controller.calculateInvoice(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'discount_amount'.tr,
                            hint: '৳ ০.০০',
                            controller: controller.discountAmountController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.discount_shape,
                            onChanged: (_) => controller.calculateInvoice(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: UInvoiceTextField(
                            label: 'paid_amount'.tr,
                            hint: '৳ ০.০০',
                            controller: controller.paidAmountController,
                            keyboardType: TextInputType.number,
                            prefixIcon: Iconsax.wallet_check,
                            onChanged: (_) => controller.calculateInvoice(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('payment_method'.tr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              const SizedBox(height: 4),
                              Obx(() => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: controller.selectedPaymentMethod.value,
                                    isExpanded: true,
                                    items: ['Cash', 'bKash', 'Nagad', 'Bank', 'Cheque'].map((m) {
                                      return DropdownMenuItem(value: m, child: Text(m, style: const TextStyle(fontSize: 13)));
                                    }).toList(),
                                    onChanged: (v) {
                                      if (v != null) controller.setPaymentMethod(v);
                                    },
                                  ),
                                ),
                              )),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),

            // --- Bottom Floating Calculation & Confirmation Dock ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(18),
                  topLeft: Radius.circular(18),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Grand Total & Due summary row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${'subtotal'.tr}:',
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            Obx(() => Text(
                              '৳ ${controller.grandTotal.value.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isLight ? Colors.black : Colors.white,
                              ),
                            )),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'remaining_due'.tr,
                              style: const TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                            Obx(() => Text(
                              '৳ ${controller.remainingDue.value.toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: controller.remainingDue.value > 0 ? UColors.lossRed : UColors.profitGreen,
                              ),
                            )),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Confirm and Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UColors.profitGreen,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () async {
                          final invoice = await controller.saveInvoiceRecord();
                          controller.resetForm();
                          Get.to(() => InvoicePreviewScreen(invoiceOverride: invoice));
                        },
                        icon: const Icon(Iconsax.receipt_21, color: Colors.white, size: 20),
                        label: Text(
                          'confirm_invoice_btn'.tr,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                        ),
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

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 16, color: UColors.profitGreen),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey),
        ),
      ],
    );
  }

  Widget _buildLangChoiceChip(String lang, String label) {
    return Obx(() {
      final isSelected = controller.memoLanguage.value == lang;
      return GestureDetector(
        onTap: () => controller.setMemoLanguage(lang),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? UColors.profitGreen : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? UColors.profitGreen : Colors.grey.withValues(alpha: 0.4)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.white : Colors.grey,
            ),
          ),
        ),
      );
    });
  }
}
