import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../utils/constraints/u_colors.dart';
import '../../../utils/constraints/u_sizes.dart';
import '../../../utils/helpers/whatsapp_helper.dart';
import '../../bills/screens/create_invoice_screen.dart';
import '../controllers/transaction_profile_controller.dart';
import 'statement_preview_screen.dart';
import 'widgets/transaction_item_card.dart';

class TransactionProfileScreen extends StatelessWidget {
  const TransactionProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TransactionProfileController());
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final person = controller.personData;
    final isClient = person['type'] == 'client' || person['type'] == 'PersonType.client';
    final name = person['name'] ?? 'Profile';
    final initials = person['initials'] ?? (name.isNotEmpty ? name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase() : 'NA');
    final subtitle = person['sub'] ?? person['projectOrRole'] ?? '';
    final phone = person['phone'] ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        elevation: 0,
        actions: [
          // 1. Direct Call Action
          if (phone.isNotEmpty)
            IconButton(
              icon: const Icon(Iconsax.call, color: UColors.profitGreen),
              tooltip: 'direct_call'.tr,
              onPressed: () => WhatsAppHelper.makePhoneCall(phone),
            ),

          // 2. Direct WhatsApp Action
          if (phone.isNotEmpty)
            IconButton(
              icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Color(0xFF25D366)),
              tooltip: 'direct_whatsapp'.tr,
              onPressed: () => WhatsAppHelper.openWhatsAppChat(phone),
            ),

          // 3. Print / Statement PDF Action
          IconButton(
            icon: const Icon(Iconsax.printer, color: UColors.profitGreen),
            tooltip: 'print_statement'.tr,
            onPressed: () => _openStatement(context, controller),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Card
            Container(
              margin: const EdgeInsets.all(14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(USizes.cardRadius),
                border: Border.all(
                  color: isLight ? Colors.grey.shade200 : UColors.borderDark,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: isClient
                              ? UColors.accentGold.withValues(alpha: 0.15)
                              : UColors.accentBlue.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initials,
                          style: TextStyle(
                            color: isClient
                                ? UColors.accentGold
                                : UColors.accentBlue,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: isLight
                                    ? UColors.textPrimaryLight
                                    : UColors.textPrimaryDark,
                              ),
                            ),
                            if (subtitle.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: UColors.textSecondaryDark,
                                ),
                              ),
                            ],
                            if (phone.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(Iconsax.call, size: 12, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Text(
                                    phone,
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14.0),
                    child: Divider(height: 1, color: UColors.borderDark),
                  ),

                  // Real Reactive Statement Metrics
                  Obx(() => Column(
                    children: [
                      _buildSummaryRow(
                        'total_billed'.tr,
                        '৳ ${controller.totalBilled.value.toStringAsFixed(0)}',
                        isLight
                            ? UColors.textPrimaryLight
                            : UColors.textPrimaryDark,
                      ),
                      const SizedBox(height: 8),
                      _buildSummaryRow(
                        'total_paid'.tr,
                        '৳ ${controller.totalPaid.value.toStringAsFixed(0)}',
                        UColors.profitGreen,
                      ),
                      const SizedBox(height: 8),
                      _buildSummaryRow(
                        'still_due'.tr,
                        controller.netDue.value > 0
                            ? '৳ ${controller.netDue.value.toStringAsFixed(0)}'
                            : 'clear_badge'.tr,
                        controller.netDue.value > 0 ? UColors.lossRed : UColors.profitGreen,
                        isBold: true,
                      ),
                    ],
                  )),
                ],
              ),
            ),

            // Action Buttons Row (Collect Due, Create Bill, Print Statement)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: UColors.profitGreen.withValues(alpha: 0.15),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            if (phone.isNotEmpty) {
                              WhatsAppHelper.sendDueReminder(
                                phone: phone,
                                clientName: name,
                                dueAmount: controller.netDue.value,
                                projectOrRole: subtitle.isEmpty ? 'হিসাব' : subtitle,
                              );
                            } else {
                              Get.snackbar(
                                'সতর্কবার্তা',
                                'কাস্টমারের মোবাইল নম্বর নেই',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: Colors.orange,
                                colorText: Colors.white,
                              );
                            }
                          },
                          icon: const Icon(Iconsax.message_notif, color: UColors.profitGreen, size: 18),
                          label: Text(
                            'collect_due_btn'.tr,
                            style: const TextStyle(
                              color: UColors.profitGreen,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isLight
                                ? Colors.grey.shade200
                                : UColors.surface3Dark,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            Get.to(
                              () => const CreateInvoiceScreen(),
                              arguments: name,
                            );
                          },
                          icon: const Icon(Iconsax.receipt_add, size: 18),
                          label: Text(
                            isClient ? 'new_bill_btn'.tr : 'new_trip_btn'.tr,
                            style: TextStyle(
                              color: isLight
                                  ? Colors.black
                                  : UColors.textPrimaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Dedicated Bank-Style Statement Button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: UColors.profitGreen,
                        side: const BorderSide(color: UColors.profitGreen, width: 1.2),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => _openStatement(context, controller),
                      icon: const Icon(Iconsax.printer, size: 18),
                      label: Text(
                        'print_statement'.tr,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Ledger History Header
            Padding(
              padding: const EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                top: 22.0,
                bottom: 10.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'history_title'.tr,
                    style: TextStyle(
                      fontSize: USizes.fontSizeLg,
                      fontWeight: FontWeight.bold,
                      color: isLight
                          ? UColors.textPrimaryLight
                          : UColors.textPrimaryDark,
                    ),
                  ),
                  Obx(() => Text(
                    '${controller.transactions.length} টি রেকর্ড',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  )),
                ],
              ),
            ),

            // Ledger List
            Obx(() {
              if (controller.transactions.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28.0),
                    child: Column(
                      children: [
                        const Icon(Iconsax.document_text, size: 40, color: Colors.grey),
                        const SizedBox(height: 8),
                        Text(
                          'no_data'.tr,
                          style: const TextStyle(color: UColors.textSecondaryDark, fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: UColors.profitGreen,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () {
                            Get.to(() => const CreateInvoiceScreen(), arguments: name);
                          },
                          icon: const Icon(Iconsax.receipt_add, size: 16, color: Colors.white),
                          label: Text(
                            'new_bill_btn'.tr,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.transactions.length,
                itemBuilder: (context, index) {
                  final tx = controller.transactions[index];
                  return UTransactionItemCard(
                    title: tx['title'],
                    subtitle: tx['subtitle'],
                    amount: tx['amount'],
                    status: tx['status'],
                    details: tx['details'],
                  );
                },
              );
            }),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _openStatement(BuildContext context, TransactionProfileController controller) {
    Get.to(
      () => StatementPreviewScreen(
        person: controller.currentPersonModel,
        entries: controller.transactions,
        totalBilled: controller.totalBilled.value,
        totalPaid: controller.totalPaid.value,
        netDue: controller.netDue.value,
        initialLanguage: 'bn',
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    Color valueColor, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: UColors.textSecondaryDark,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
