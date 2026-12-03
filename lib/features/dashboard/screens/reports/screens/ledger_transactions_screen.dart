import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:finalcial_management/data/models/transaction_model.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/features/dashboard/screens/reports/controllers/ledger_controller.dart';
import 'widgets/ledger_item_tile.dart';

class LedgerTransactionsScreen extends StatelessWidget {
  const LedgerTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LedgerController controller = Get.put(LedgerController());
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text('ledger_title'.tr),
        elevation: 0,
        centerTitle: false,
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(14),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isLight ? Colors.grey.shade200 : UColors.borderDark,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'cash_in'.tr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: UColors.textSecondaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Obx(
                        () => Text(
                          '৳${controller.totalCashIn.value.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: UColors.profitGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 35,
                  color: isLight ? Colors.grey.shade300 : UColors.borderDark,
                ),
                const SizedBox(width: 16),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'cash_out'.tr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: UColors.textSecondaryDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Obx(
                        () => Text(
                          '৳${controller.totalCashOut.value.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: UColors.lossRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Obx(() {
              if (controller.allTransactions.isEmpty) {
                return Center(
                  child: Text(
                    'no_data'.tr,
                    style: const TextStyle(color: UColors.textSecondaryDark),
                  ),
                );
              }
              return ListView.builder(
                itemCount: controller.allTransactions.length,
                itemBuilder: (context, index) {
                  final tx = controller.allTransactions[index];
                  return ULedgerItemTile(
                    title: tx.title,
                    category: tx.category,
                    amount: tx.amount,
                    method: tx.paymentMethod,
                    date: '${tx.date.day} ${_monthName(tx.date.month)} ${tx.date.year}',
                    isCashIn: tx.type == TransactionType.cashIn,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = ['জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', 'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে'];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }
}
