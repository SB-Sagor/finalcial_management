import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/features/dashboard/screens/reports/controllers/ledger_controller.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/utils/constraints/u_sizes.dart';

class UDashboardAccountsCard extends StatelessWidget {
  const UDashboardAccountsCard({super.key});

  void _showTransferDialog(BuildContext context, LedgerController controller) {
    String fromAccount = 'Cash';
    String toAccount = 'Bank';
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'fund_transfer_title'.tr,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Get.back(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'fund_transfer_desc'.tr,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // From Account Selector
                  Text('transfer_from'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildAccountChip('Cash', 'ক্যাশ বাক্স', Iconsax.wallet_3, fromAccount == 'Cash', (val) {
                        setState(() {
                          fromAccount = val;
                          if (toAccount == val) toAccount = val == 'Cash' ? 'Bank' : 'Cash';
                        });
                      }),
                      const SizedBox(width: 8),
                      _buildAccountChip('bKash', 'বিকাশ/নগদ', Iconsax.mobile, fromAccount == 'bKash', (val) {
                        setState(() {
                          fromAccount = val;
                          if (toAccount == val) toAccount = val == 'bKash' ? 'Cash' : 'bKash';
                        });
                      }),
                      const SizedBox(width: 8),
                      _buildAccountChip('Bank', 'ব্যাংক', Iconsax.bank, fromAccount == 'Bank', (val) {
                        setState(() {
                          fromAccount = val;
                          if (toAccount == val) toAccount = val == 'Bank' ? 'Cash' : 'Bank';
                        });
                      }),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // To Account Selector
                  Text('transfer_to'.tr, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildAccountChip('Cash', 'ক্যাশ বাক্স', Iconsax.wallet_3, toAccount == 'Cash', (val) {
                        setState(() {
                          toAccount = val;
                          if (fromAccount == val) fromAccount = val == 'Cash' ? 'Bank' : 'Cash';
                        });
                      }),
                      const SizedBox(width: 8),
                      _buildAccountChip('bKash', 'বিকাশ/নগদ', Iconsax.mobile, toAccount == 'bKash', (val) {
                        setState(() {
                          toAccount = val;
                          if (fromAccount == val) fromAccount = val == 'bKash' ? 'Cash' : 'bKash';
                        });
                      }),
                      const SizedBox(width: 8),
                      _buildAccountChip('Bank', 'ব্যাংক', Iconsax.bank, toAccount == 'Bank', (val) {
                        setState(() {
                          toAccount = val;
                          if (fromAccount == val) fromAccount = val == 'Bank' ? 'Cash' : 'Bank';
                        });
                      }),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'transfer_amount'.tr,
                      hintText: '৳০.০০',
                      prefixIcon: const Icon(Iconsax.dollar_circle, size: 20, color: UColors.profitGreen),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Note (Optional)
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: 'optional_note'.tr,
                      hintText: 'যেমন: ব্যাংকে নগদ জমা / এটিএম উত্তোলন',
                      prefixIcon: const Icon(Iconsax.note_text, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Confirm Button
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
                        final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
                        if (amt <= 0) {
                          Get.snackbar('সতর্কবার্তা', 'সঠিক টাকার পরিমাণ লিখুন',
                              snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange, colorText: Colors.white);
                          return;
                        }
                        if (fromAccount == toAccount) {
                          Get.snackbar('সতর্কবার্তা', 'উৎস এবং গন্তব্য অ্যাকাউন্ট ভিন্ন হতে হবে',
                              snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange, colorText: Colors.white);
                          return;
                        }

                        Get.back();
                        await controller.transferFunds(
                          fromAccount: fromAccount,
                          toAccount: toAccount,
                          amount: amt,
                          note: noteController.text.trim(),
                        );
                        Get.snackbar('সফল', '৳${amt.toStringAsFixed(0)} সফলভাবে স্থানান্তর করা হয়েছে',
                            snackPosition: SnackPosition.BOTTOM, backgroundColor: UColors.profitGreen, colorText: Colors.white);
                      },
                      icon: const Icon(Iconsax.tick_circle, color: Colors.white),
                      label: Text(
                        'confirm_transfer'.tr,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildAccountChip(String id, String label, IconData icon, bool isSelected, Function(String) onSelect) {
    return Expanded(
      child: InkWell(
        onTap: () => onSelect(id),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? UColors.profitGreen.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? UColors.profitGreen : Colors.grey.shade400,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(icon, size: 16, color: isSelected ? UColors.profitGreen : Colors.grey),
              const SizedBox(height: 4),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? UColors.profitGreen : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = LedgerController.instance;
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    final dividerColor = isLight ? Colors.grey.shade300 : UColors.borderDark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(USizes.cardRadius),
        border: Border.all(color: dividerColor, width: 1),
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Iconsax.empty_wallet_change, size: 16, color: UColors.accentBlue),
                  const SizedBox(width: 6),
                  Text(
                    'account_balances_title'.tr,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              InkWell(
                onTap: () => _showTransferDialog(context, controller),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: [
                      const Icon(Iconsax.arrow_swap_horizontal, size: 14, color: UColors.accentBlue),
                      const SizedBox(width: 4),
                      Text(
                        'transfer_funds_btn'.tr,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: UColors.accentBlue),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 3-Account Balances Row
          Obx(
            () => Row(
              children: [
                // 1. Cash Drawer
                _buildAccountTile(
                  title: 'account_cash'.tr,
                  amount: controller.cashDrawerBalance.value,
                  icon: Iconsax.wallet_3,
                  iconColor: UColors.profitGreen,
                  isLight: isLight,
                ),
                const SizedBox(width: 8),

                // 2. bKash / Nagad
                _buildAccountTile(
                  title: 'account_bkash'.tr,
                  amount: controller.bkashBalance.value,
                  icon: Iconsax.mobile,
                  iconColor: const Color(0xFFE2136E),
                  isLight: isLight,
                ),
                const SizedBox(width: 8),

                // 3. Bank Account
                _buildAccountTile(
                  title: 'account_bank'.tr,
                  amount: controller.bankBalance.value,
                  icon: Iconsax.bank,
                  iconColor: UColors.accentBlue,
                  isLight: isLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountTile({
    required String title,
    required double amount,
    required IconData icon,
    required Color iconColor,
    required bool isLight,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: iconColor.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 12, color: iconColor),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isLight ? Colors.black54 : Colors.grey,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '৳${amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: amount < 0 ? UColors.lossRed : (isLight ? Colors.black87 : Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
