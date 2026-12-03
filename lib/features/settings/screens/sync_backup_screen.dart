import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import '../controllers/sync_backup_controller.dart';

class SyncBackupScreen extends StatelessWidget {
  const SyncBackupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SyncBackupController());
    final isLight = Theme.of(context).brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'sync_title'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Get.back(),
        ),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Live Status Card ---
            Obx(() {
              Color statusColor = UColors.profitGreen;
              IconData statusIcon = Iconsax.cloud_add;
              String statusTitle = 'synced_status'.tr;
              String statusText = 'synced_desc'.tr;

              if (controller.syncStatus.value == 'offline') {
                statusColor = UColors.accentGold;
                statusIcon = Iconsax.cloud_notif;
                statusTitle = 'offline_status'.tr;
                statusText = 'offline_desc'.tr;
              } else if (controller.syncStatus.value == 'syncing') {
                statusColor = UColors.accentBlue;
                statusIcon = Iconsax.cloud_lightning;
                statusTitle = 'syncing_status'.tr;
                statusText = 'syncing_desc'.tr;
              }

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.3),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: [
                    controller.syncStatus.value == 'syncing'
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: UColors.accentBlue,
                            ),
                          )
                        : Icon(statusIcon, color: statusColor, size: 24),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusTitle,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: statusColor,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              color: isLight
                                  ? Colors.black87
                                  : Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 18),

            // --- Local Database Statistics ---
            Text(
              'local_db_title'.tr,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isLight ? Colors.grey.shade200 : UColors.borderDark,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'total_tx_records'.tr,
                        style: const TextStyle(
                          fontSize: 13,
                          color: UColors.textSecondaryDark,
                        ),
                      ),
                      Obx(
                        () => Text(
                          '${controller.totalLocalTransactions.value} ${'device_records_unit'.tr}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Divider(height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'total_directory'.tr,
                        style: const TextStyle(
                          fontSize: 13,
                          color: UColors.textSecondaryDark,
                        ),
                      ),
                      Obx(
                        () => Text(
                          '${controller.totalLocalClients.value} ${'persons_unit'.tr}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Divider(height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'total_invoices'.tr,
                        style: const TextStyle(
                          fontSize: 13,
                          color: UColors.textSecondaryDark,
                        ),
                      ),
                      Obx(
                        () => Text(
                          '${controller.totalLocalInvoices.value} ${'device_records_unit'.tr}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Divider(height: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'last_backup'.tr,
                        style: const TextStyle(
                          fontSize: 13,
                          color: UColors.textSecondaryDark,
                        ),
                      ),
                      Obx(
                        () => Text(
                          controller.lastBackupTime.value,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: UColors.profitGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- Manual Backup & Restore Tools ---
            Text(
              'manual_backup_title'.tr,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isLight ? Colors.grey.shade200 : UColors.borderDark,
                ),
              ),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1A25D366),
                      child: Icon(
                        Iconsax.share,
                        color: UColors.profitGreen,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'share_backup_file'.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      'share_backup_file_sub'.tr,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: Colors.grey,
                    ),
                    onTap: () => controller.shareBackupFile(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1AF3A63B),
                      child: Icon(
                        Iconsax.copy,
                        color: UColors.accentGold,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'export_backup'.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      'export_backup_sub'.tr,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Iconsax.copy,
                        size: 18,
                        color: UColors.accentGold,
                      ),
                      onPressed: () => controller.copyBackupJson(),
                    ),
                    onTap: () => controller.copyBackupJson(),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0x1A0D84FE),
                      child: Icon(
                        Iconsax.import_2,
                        color: UColors.accentBlue,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      'restore_backup'.tr,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    subtitle: Text(
                      'restore_backup_sub'.tr,
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: Colors.grey,
                    ),
                    onTap: () => _showRestoreDialog(context, controller),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // --- Cloud Action Buttons ---
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                        color: isLight
                            ? Colors.grey.shade400
                            : UColors.borderDark,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => controller.simulateOfflineMode(),
                    child: Text(
                      'simulate_offline_btn'.tr,
                      style: const TextStyle(
                        color: UColors.textSecondaryDark,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Obx(
                    () => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            controller.syncStatus.value == 'syncing'
                            ? Colors.grey
                            : UColors.profitGreen,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => controller.triggerCloudSync(),
                      child: Text(
                        controller.syncStatus.value == 'syncing'
                            ? 'syncing_status'.tr
                            : 'sync_now_btn'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showRestoreDialog(
    BuildContext context,
    SyncBackupController controller,
  ) {
    final textController = TextEditingController();

    Get.defaultDialog(
      title: 'restore_dialog_title'.tr,
      titleStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
      contentPadding: const EdgeInsets.all(16),
      content: Column(
        children: [
          Text(
            'restore_dialog_hint'.tr,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: textController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: '{"version": "1.0", ...}',
              hintStyle: const TextStyle(fontSize: 11, color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.all(10),
            ),
          ),
        ],
      ),
      textConfirm: 'confirm_restore'.tr,
      confirmTextColor: Colors.white,
      buttonColor: UColors.profitGreen,
      textCancel: 'cancel'.tr,
      onConfirm: () async {
        final text = textController.text.trim();
        if (text.isNotEmpty) {
          Get.back();
          await controller.restoreFromJson(text);
        }
      },
    );
  }
}
