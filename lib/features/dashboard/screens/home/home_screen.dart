import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import '../../../bills/screens/create_invoice_screen.dart';
import '../../../expenses/screens/add_trip_expense_screen.dart';
import '../../../settings/screens/settings_screen.dart';
import '../../../settings/screens/sync_backup_screen.dart';
import 'business_reports_screen.dart';
import 'dues_ledger_screen.dart';
import 'widgets/dashboard_balance_container.dart';
import 'widgets/dashboard_accounts_card.dart';
import 'widgets/dashboard_mint_graph.dart';
import 'widgets/quick_action_card.dart';
import 'quick_hub_client_screen.dart';
import 'quick_hub_employee_screen.dart';
import 'package:finalcial_management/features/dashboard/screens/reports/controllers/ledger_controller.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final LedgerController ledgerController = Get.put(LedgerController());

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'BusinessBro',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.cloud_change, color: UColors.accentBlue),
            onPressed: () => Get.to(() => const SyncBackupScreen()),
          ),
          IconButton(
            icon: const Icon(Iconsax.user_edit),
            onPressed: () => Get.to(() => const SettingsScreen()),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Unified Cash Flow Card: Cash In & Total Expense in One Container
            Obx(
              () => UDashboardBalancedContainer(
                cashInTitle: 'live_cash_in'.tr,
                cashInAmount: '৳${ledgerController.totalCashIn.value.toStringAsFixed(0)}',
                cashOutTitle: 'live_cash_out'.tr,
                cashOutAmount: '৳${ledgerController.totalCashOut.value.toStringAsFixed(0)}',
                subtitle: 'current_month_live'.tr,
              ),
            ),

            // Multi-Account Balance Breakdown & Fund Transfer
            const UDashboardAccountsCard(),

            const SizedBox(height: 10),

            // --- Premium Fixed Grid Layout ---
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              childAspectRatio: 0.95,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: [
                UQuickActionCard(
                  title: 'quick_create_bill'.tr,
                  icon: Iconsax.receipt_2,
                  iconColor: UColors.profitGreen,
                  onTap: () => Get.to(() => const CreateInvoiceScreen()),
                ),
                UQuickActionCard(
                  title: 'quick_add_expense'.tr,
                  icon: Iconsax.card_send,
                  iconColor: UColors.lossRed,
                  onTap: () => Get.to(() => const AddTripExpenseScreen()),
                ),
                UQuickActionCard(
                  title: 'quick_clients'.tr,
                  icon: Iconsax.user_square,
                  iconColor: UColors.accentBlue,
                  onTap: () => Get.to(
                    () => const QuickHubClientScreen(),
                  ), // Redirects to Client Hub Screen
                ),
                UQuickActionCard(
                  title: 'quick_employees'.tr,
                  icon: Iconsax.people,
                  iconColor: UColors.purple,
                  onTap: () => Get.to(
                    () => const QuickHubEmployeeScreen(),
                  ), // Redirects to Employee Hub Screen
                ),
                UQuickActionCard(
                  title: 'quick_due'.tr,
                  icon: Iconsax.document_filter,
                  iconColor: UColors.accentGold,
                  onTap: () => Get.to(() => const DuesLedgerScreen()),
                ),
                UQuickActionCard(
                  title: 'quick_reports'.tr,
                  icon: Iconsax.document_text,
                  iconColor: UColors.accentBlue,
                  onTap: () => Get.to(() => const BusinessReportsScreen()),
                ),
              ],
            ),

            // Premium Reference Analytics Section (Image Standard)
            const UDashboardMintGraph(),
          ],
        ),
      ),
    );
  }
}
