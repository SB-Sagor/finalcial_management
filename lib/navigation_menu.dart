import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'features/dashboard/screens/home/home_screen.dart';
import 'features/dashboard/screens/bills/bill_screen.dart';
import 'features/dashboard/screens/reports/screens/ledger_transactions_screen.dart';
import 'features/people/screens/people_screen.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    final Color unselectedIconColor = isLight
        ? UColors.textSecondaryLight
        : UColors.textSecondaryDark;

    return Scaffold(
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
      bottomNavigationBar: Obx(
        () => Container(
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: isLight ? Colors.grey.shade200 : UColors.borderDark,
                width: 1,
              ),
            ),
          ),
          child: NavigationBar(
            elevation: 0,
            selectedIndex: controller.selectedIndex.value,
            backgroundColor: theme.scaffoldBackgroundColor,
            indicatorColor: isLight
                ? Colors.grey.shade200
                : UColors.surface2Dark,
            onDestinationSelected: (index) =>
                controller.selectedIndex.value = index,
            destinations: [
              NavigationDestination(
                icon: Icon(Iconsax.home, color: unselectedIconColor),
                selectedIcon: const Icon(
                  Iconsax.home5,
                  color: UColors.profitGreen,
                ),
                label: 'nav_home'.tr,
              ),
              NavigationDestination(
                icon: Icon(Iconsax.receipt_2, color: unselectedIconColor),
                selectedIcon: const Icon(
                  Iconsax.receipt_item5,
                  color: UColors.profitGreen,
                ),
                label: 'nav_bills'.tr,
              ),
              NavigationDestination(
                icon: Icon(Iconsax.tag_user, color: unselectedIconColor),
                selectedIcon: const Icon(
                  Iconsax.tag_user5,
                  color: UColors.profitGreen,
                ),
                label: 'nav_directory'.tr,
              ),
              NavigationDestination(
                icon: Icon(Iconsax.graph, color: unselectedIconColor),
                selectedIcon: const Icon(
                  Iconsax.graph5,
                  color: UColors.profitGreen,
                ),
                label: 'nav_ledger'.tr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavigationController extends GetxController {
  RxInt selectedIndex = 0.obs;

  final List<Widget> screens = [
    const HomeScreen(),
    const BillScreen(),
    const PeopleScreen(),
    const LedgerTransactionsScreen(),
  ];
}
