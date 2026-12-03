import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../utils/constraints/u_colors.dart';
import '../../dashboard/controllers/theme_controller.dart';
import 'widgets/settings_tile.dart';
import 'business_profile_screen.dart';
import 'sync_backup_screen.dart';
import 'pin_lock_screen.dart';
import '../../../data/services/storage_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = ThemeController.instance;

    return Scaffold(
      appBar: AppBar(
        title: Text('settings_title'.tr),
        centerTitle: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          /// Business Profile Tile
          USettingsTile(
            title: 'business_profile_tile'.tr,
            subtitle: 'business_profile_subtitle'.tr,
            icon: Iconsax.shop,
            onTap: () => Get.to(() => const BusinessProfileScreen()),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ),

          /// Language
          USettingsTile(
            title: 'language_tile'.tr,
            subtitle: 'language_subtitle'.tr,
            icon: Iconsax.language_square,
            onTap: () => _showLanguageBottomSheet(controller),
            trailing: Obx(() {
              String langDisplay;
              switch (controller.currentLanguage.value) {
                case 'en':
                  langDisplay = 'English';
                  break;
                case 'bn':
                  langDisplay = 'বাংলা';
                  break;
                case 'mix':
                default:
                  langDisplay = 'বাংলিশ (Mix)';
                  break;
              }
              return Text(
                langDisplay,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: UColors.profitGreen,
                ),
              );
            }),
          ),

          /// Theme
          Obx(
            () => USettingsTile(
              title: 'dark_mode_tile'.tr,
              subtitle: 'dark_mode_subtitle'.tr,
              icon: Iconsax.moon,
              onTap: controller.toggleTheme,
              trailing: Switch.adaptive(
                value: controller.isDarkMode.value,
                activeTrackColor: UColors.profitGreen,
                onChanged: (_) => controller.toggleTheme(),
              ),
            ),
          ),

          /// Backup & Sync
          USettingsTile(
            title: 'backup_sync_tile'.tr,
            subtitle: 'backup_sync_subtitle'.tr,
            icon: Iconsax.cloud_change,
            onTap: () => Get.to(() => const SyncBackupScreen()),
            trailing: const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey,
            ),
          ),

          /// App Security PIN Lock
          Obx(
            () => USettingsTile(
              title: 'pin_lock_tile'.tr,
              subtitle: StorageService.instance.isPinLocked.value
                  ? 'pin_lock_enabled_sub'.tr
                  : 'pin_lock_subtitle'.tr,
              icon: Iconsax.shield_security,
              onTap: () {
                if (StorageService.instance.isPinLocked.value) {
                  _showPinOptionsBottomSheet(context);
                } else {
                  Get.to(() => const PinLockScreen(mode: PinLockMode.setup));
                }
              },
              trailing: Switch.adaptive(
                value: StorageService.instance.isPinLocked.value,
                activeTrackColor: UColors.profitGreen,
                onChanged: (val) {
                  if (val) {
                    Get.to(() => const PinLockScreen(mode: PinLockMode.setup));
                  } else {
                    Get.to(
                      () => const PinLockScreen(mode: PinLockMode.disable),
                    );
                  }
                },
              ),
            ),
          ),

          USettingsTile(
            title: 'version_tile'.tr,
            subtitle: 'BusinessBro Production Build',
            icon: Iconsax.info_circle,
            onTap: () {},
            trailing: const Text(
              'v1.0.0',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }

  void _showLanguageBottomSheet(ThemeController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Get.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'select_language_title'.tr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Option 1: English
            Obx(
              () => ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                tileColor: controller.currentLanguage.value == 'en'
                    ? UColors.profitGreen.withValues(alpha: 0.08)
                    : null,
                leading: const CircleAvatar(
                  backgroundColor: Color(0x1A0D84FE),
                  child: Text(
                    'EN',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: UColors.accentBlue,
                      fontSize: 13,
                    ),
                  ),
                ),
                title: Text(
                  'lang_english'.tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  'lang_english_sub'.tr,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                trailing: controller.currentLanguage.value == 'en'
                    ? const Icon(Icons.check_circle, color: UColors.profitGreen)
                    : null,
                onTap: () {
                  controller.changeLanguage('en');
                  Get.back();
                },
              ),
            ),
            const SizedBox(height: 6),

            // Option 2: বাংলা
            Obx(
              () => ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                tileColor: controller.currentLanguage.value == 'bn'
                    ? UColors.profitGreen.withValues(alpha: 0.08)
                    : null,
                leading: const CircleAvatar(
                  backgroundColor: Color(0x1A2ECC71),
                  child: Text(
                    'বাং',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: UColors.profitGreen,
                      fontSize: 13,
                    ),
                  ),
                ),
                title: Text(
                  'lang_bangla'.tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  'lang_bangla_sub'.tr,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                trailing: controller.currentLanguage.value == 'bn'
                    ? const Icon(Icons.check_circle, color: UColors.profitGreen)
                    : null,
                onTap: () {
                  controller.changeLanguage('bn');
                  Get.back();
                },
              ),
            ),
            const SizedBox(height: 6),

            // Option 3: বাংলিশ (Mix Mode)
            Obx(
              () => ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                tileColor: controller.currentLanguage.value == 'mix'
                    ? UColors.profitGreen.withValues(alpha: 0.08)
                    : null,
                leading: const CircleAvatar(
                  backgroundColor: Color(0x1AF3A63B),
                  child: Text(
                    'Mix',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: UColors.accentGold,
                      fontSize: 12,
                    ),
                  ),
                ),
                title: Text(
                  'lang_mix'.tr,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  'lang_mix_sub'.tr,
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
                trailing: controller.currentLanguage.value == 'mix'
                    ? const Icon(Icons.check_circle, color: UColors.profitGreen)
                    : null,
                onTap: () {
                  controller.changeLanguage('mix');
                  Get.back();
                },
              ),
            ),

            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showPinOptionsBottomSheet(BuildContext context) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Get.theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'pin_lock_options_title'.tr,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: const CircleAvatar(
                backgroundColor: Color(0x1A0D84FE),
                child: Icon(Iconsax.key, color: UColors.accentBlue, size: 20),
              ),
              title: Text(
                'pin_lock_change_btn'.tr,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              subtitle: Text(
                'pin_lock_new_pin'.tr,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey,
              ),
              onTap: () {
                Get.back();
                Get.to(() => const PinLockScreen(mode: PinLockMode.setup));
              },
            ),
            const SizedBox(height: 8),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              leading: const CircleAvatar(
                backgroundColor: Color(0x1AE74C3C),
                child: Icon(
                  Iconsax.lock_slash,
                  color: UColors.lossRed,
                  size: 20,
                ),
              ),
              title: Text(
                'pin_lock_disable_btn'.tr,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: UColors.lossRed,
                ),
              ),
              subtitle: Text(
                'pin_lock_disabled'.tr,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey,
              ),
              onTap: () {
                Get.back();
                Get.to(() => const PinLockScreen(mode: PinLockMode.disable));
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
