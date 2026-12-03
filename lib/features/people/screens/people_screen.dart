import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../data/models/person_model.dart';
import '../../../utils/constraints/u_colors.dart';
import '../../../utils/helpers/whatsapp_helper.dart';
import '../../dashboard/screens/home/add_new_client_screen.dart';
import '../../dashboard/screens/home/add_new_employee_screen.dart';
import '../controllers/people_controller.dart';
import '../controllers/transaction_profile_controller.dart';
import 'transaction_profile_screen.dart';
import 'widgets/people_card.dart';
import 'widgets/search_input_field.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(PeopleController());
    final profileController = Get.put(TransactionProfileController());
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text('people_title'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: false,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync_rounded, color: UColors.profitGreen),
            tooltip: 'sync_phone_contacts'.tr,
            onPressed: () => controller.loadPhoneAndDbContacts(),
          ),
          IconButton(
            icon: const Icon(Iconsax.book, color: UColors.profitGreen),
            tooltip: 'import_from_phonebook'.tr,
            onPressed: () => controller.importClientFromPhonebook(),
          ),
          const SizedBox(width: 4),
        ],
      ),

      body: Column(
        children: [
          USearchInputField(
            controller: controller.searchController,
            hintText: 'search_hint'.tr,
            onChanged: (value) => controller.onSearchChanged(value),
          ),

          // Overview / Clients / Staff Segment Tabs
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: isLight ? Colors.grey.shade200 : UColors.surface2Dark,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Obx(() => Row(
              children: ['all', 'clients', 'employees'].map((tab) {
                final isSelected = controller.selectedTab.value == tab;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => controller.changeTab(tab),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isLight ? Colors.white : UColors.surface3Dark)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tab == 'all' ? 'tab_all'.tr : (tab == 'clients' ? 'tab_clients'.tr : 'tab_employees'.tr),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                          color: isSelected
                              ? (isLight ? Colors.black : UColors.textPrimaryDark)
                              : (isLight ? Colors.grey.shade600 : UColors.textSecondaryDark),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            )),
          ),

          // Filter Chips (All, Receivables, Settled, Recent)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Obx(() => Row(
              children: [
                _buildFilterChip(controller, 'all', 'filter_all'.tr),
                _buildFilterChip(controller, 'due', 'filter_due'.tr),
                _buildFilterChip(controller, 'clear', 'filter_clear'.tr),
                _buildFilterChip(controller, 'new', 'filter_new'.tr),
              ],
            )),
          ),

          // Left-side Contacts Count Badge & Sync Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // LEFT SIDE: Total Contacts Count Badge
                Obx(() {
                  final filteredCount = controller.filteredPeople.length;
                  final totalPhone = controller.totalPhoneContactsCount.value;
                  return Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: UColors.profitGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: UColors.profitGreen.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Iconsax.profile_2user, size: 14, color: UColors.profitGreen),
                            const SizedBox(width: 5),
                            Text(
                              '$filteredCount ${'total_contacts_count'.tr}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: UColors.profitGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (totalPhone > 0) ...[
                        const SizedBox(width: 6),
                        Text(
                          '($totalPhone ${'phone_contact_badge'.tr})',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ],
                  );
                }),

                // RIGHT SIDE: Sync Status / Action
                Obx(() => InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: controller.isLoadingContacts.value
                      ? null
                      : () => controller.loadPhoneAndDbContacts(),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (controller.isLoadingContacts.value)
                          const SizedBox(
                            width: 12,
                            height: 12,
                            child: CircularProgressIndicator(strokeWidth: 2, color: UColors.profitGreen),
                          )
                        else
                          const Icon(Icons.sync_rounded, size: 15, color: UColors.profitGreen),
                        const SizedBox(width: 4),
                        Text(
                          controller.isLoadingContacts.value ? 'লোড হচ্ছে...' : 'sync_phone_contacts'.tr,
                          style: const TextStyle(fontSize: 11, color: UColors.profitGreen, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          ),

          const SizedBox(height: 2),

          // Contact Cards List
          Expanded(
            child: Obx(() {
              if (controller.isLoadingContacts.value && controller.peopleList.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: UColors.profitGreen),
                      SizedBox(height: 12),
                      Text('মোবাইলের কন্টাক্ট ও হিসাব লোড হচ্ছে...', style: TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                );
              }

              final list = controller.filteredPeople;
              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Iconsax.user_search, size: 48, color: Colors.grey),
                      const SizedBox(height: 8),
                      Text('no_data'.tr, style: const TextStyle(color: UColors.textSecondaryDark)),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => controller.loadPhoneAndDbContacts(),
                        icon: const Icon(Icons.sync_rounded, size: 16),
                        label: Text('sync_phone_contacts'.tr),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                itemCount: list.length,
                padding: const EdgeInsets.only(bottom: 80),
                itemBuilder: (context, index) {
                  final person = list[index];
                  final isPhone = person.id.startsWith('phone_');

                  return UPeopleCard(
                    name: person.name,
                    subtitle: person.displaySubtitle,
                    initials: person.initials,
                    dueAmount: person.dueOrAdvanceAmount.toInt(),
                    isClient: person.type == PersonType.client,
                    phone: person.phone,
                    isPhoneContact: isPhone,
                    onCall: person.phone.isNotEmpty
                        ? () => WhatsAppHelper.makePhoneCall(person.phone)
                        : null,
                    onWhatsApp: person.phone.isNotEmpty
                        ? () => WhatsAppHelper.openWhatsAppChat(person.phone)
                        : null,
                    onTap: () {
                      profileController.loadProfile({
                        ...person.toMap(),
                        'initials': person.initials,
                        'sub': person.displaySubtitle,
                        'due': person.dueOrAdvanceAmount.toInt(),
                      });
                      Get.to(() => const TransactionProfileScreen());
                    },
                  );
                },
              );
            }),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: UColors.profitGreen,
        onPressed: () => _showAddOptions(context, controller),
        icon: const Icon(Iconsax.user_add, color: Colors.white),
        label: Text('new_client_or_staff_btn'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  void _showAddOptions(BuildContext context, PeopleController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'choose_add_option'.tr,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),

            // Option 1: Fast Phonebook Contact Import
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0x1A25D366),
                child: Icon(Iconsax.book, color: UColors.profitGreen, size: 22),
              ),
              title: Text('import_from_phonebook'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text('import_from_phonebook_subtitle'.tr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              onTap: () {
                Get.back();
                controller.importClientFromPhonebook();
              },
            ),
            const Divider(height: 1),

            // Option 2: Add New Client (Manual Form)
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0x1A0D84FE),
                child: Icon(Iconsax.user_add, color: UColors.accentBlue, size: 22),
              ),
              title: Text('add_new_client'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text('add_new_client_subtitle'.tr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              onTap: () {
                Get.back();
                Get.to(() => const AddNewClientScreen());
              },
            ),
            const Divider(height: 1),

            // Option 3: Add New Employee
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: Color(0x1AFF9500),
                child: Icon(Iconsax.profile_2user, color: UColors.accentGold, size: 22),
              ),
              title: Text('add_new_staff'.tr, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              subtitle: Text('add_new_staff_subtitle'.tr, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              onTap: () {
                Get.back();
                Get.to(() => const AddNewEmployeeScreen());
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(PeopleController controller, String filterKey, String label) {
    final isSelected = controller.selectedFilter.value == filterKey;
    return GestureDetector(
      onTap: () => controller.changeFilter(filterKey),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? UColors.profitGreen.withValues(alpha: 0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? UColors.profitGreen : Colors.grey.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            color: isSelected ? UColors.profitGreen : UColors.textSecondaryDark,
          ),
        ),
      ),
    );
  }
}
