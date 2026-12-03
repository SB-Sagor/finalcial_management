import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/data/services/pdf_report_service.dart';
import 'report_preview_screen.dart';
import '../../../expenses/screens/fleet_vehicle_ledger_screen.dart';

class BusinessReportsScreen extends StatelessWidget {
  const BusinessReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    final pdfService = PdfReportService.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text('reports_title'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'reports_subtitle'.tr,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
            const SizedBox(height: 12),

            // Report Option 1: Full Ledger PDF
            _buildReportCard(
              context: context,
              title: 'report_ledger_title'.tr,
              subtitle: 'report_ledger_desc'.tr,
              icon: Iconsax.document_text5,
              iconColor: UColors.accentBlue,
              isLight: isLight,
              onTap: () {
                final timestamp = DateTime.now().millisecondsSinceEpoch;
                Get.to(() => ReportPreviewScreen(
                      title: 'report_ledger_title'.tr,
                      pdfGenerator: () => pdfService.generateFullLedgerPdf(),
                      fileName: 'ledger_report_$timestamp.pdf',
                    ));
              },
            ),

            // Report Option 2: Sales & Profit Sheet
            _buildReportCard(
              context: context,
              title: 'report_pl_title'.tr,
              subtitle: 'report_pl_desc'.tr,
              icon: Iconsax.status_up5,
              iconColor: UColors.profitGreen,
              isLight: isLight,
              onTap: () {
                final timestamp = DateTime.now().millisecondsSinceEpoch;
                Get.to(() => ReportPreviewScreen(
                      title: 'report_pl_title'.tr,
                      pdfGenerator: () => pdfService.generateProfitLossPdf(),
                      fileName: 'profit_loss_statement_$timestamp.pdf',
                    ));
              },
            ),

            // Report Option 3: Dues List
            _buildReportCard(
              context: context,
              title: 'report_due_title'.tr,
              subtitle: 'report_due_desc'.tr,
              icon: Iconsax.document_filter5,
              iconColor: UColors.accentGold,
              isLight: isLight,
              onTap: () {
                final timestamp = DateTime.now().millisecondsSinceEpoch;
                Get.to(() => ReportPreviewScreen(
                      title: 'report_due_title'.tr,
                      pdfGenerator: () => pdfService.generateDueListPdf(),
                      fileName: 'due_list_report_$timestamp.pdf',
                    ));
              },
            ),

            // Report Option 4: Fleet Vehicle & Trip Profit/Loss
            _buildReportCard(
              context: context,
              title: 'report_fleet_title'.tr,
              subtitle: 'report_fleet_desc'.tr,
              icon: Iconsax.truck_fast,
              iconColor: UColors.purple,
              isLight: isLight,
              onTap: () {
                Get.to(() => const FleetVehicleLedgerScreen());
              },
            ),

            const Spacer(),

            // Help Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isLight ? Colors.grey.shade50 : const Color(0xFF121318),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: isLight ? Colors.grey.shade200 : const Color(0xFF1F212A)),
              ),
              child: Row(
                children: [
                  const Icon(Iconsax.info_circle5, color: UColors.accentBlue, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'reports_footer_info'.tr,
                      style: TextStyle(fontSize: 12, color: isLight ? Colors.black54 : Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required bool isLight,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isLight ? Colors.grey.shade200 : const Color(0xFF222431)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: iconColor.withValues(alpha: 0.1),
          child: Icon(icon, color: iconColor),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isLight ? Colors.grey.shade100 : const Color(0xFF1C1D24),
            shape: BoxShape.circle,
          ),
          child: const Icon(Iconsax.export_1, size: 16, color: Colors.grey),
        ),
        onTap: onTap,
      ),
    );
  }
}
