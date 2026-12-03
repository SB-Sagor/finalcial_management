import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:finalcial_management/data/models/invoice_model.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'package:finalcial_management/utils/helpers/whatsapp_helper.dart';
import '../../../bills/controllers/invoice_controller.dart';
import '../../../bills/screens/create_invoice_screen.dart';
import '../../../bills/screens/invoice_preview_screen.dart';
import '../../../people/screens/widgets/search_input_field.dart';

class BillScreen extends StatefulWidget {
  const BillScreen({super.key});

  @override
  State<BillScreen> createState() => _BillScreenState();
}

class _BillScreenState extends State<BillScreen> {
  final InvoiceController controller = Get.put(InvoiceController());
  final TextEditingController searchController = TextEditingController();
  String selectedFilter = 'all'; // 'all', 'due', 'paid'
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    controller.loadAllInvoices();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'all_bills_title'.tr,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.receipt_add, color: UColors.profitGreen),
            tooltip: 'quick_create_bill'.tr,
            onPressed: () => Get.to(() => const CreateInvoiceScreen()),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Top Statistics Row
          Obx(() {
            final invoices = controller.allInvoices;
            final totalBilled = invoices.fold<double>(0.0, (sum, i) => sum + i.grandTotal);
            final totalPaid = invoices.fold<double>(0.0, (sum, i) => sum + i.paidAmount);
            final totalDue = invoices.fold<double>(0.0, (sum, i) => sum + i.remainingDue);

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isLight ? Colors.grey.shade200 : UColors.borderDark,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSummaryColumn(
                      'total_invoiced'.tr,
                      '৳${totalBilled.toStringAsFixed(0)}',
                      isLight ? Colors.black87 : UColors.textPrimaryDark,
                    ),
                  ),
                  Container(width: 1, height: 35, color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                  Expanded(
                    child: _buildSummaryColumn(
                      'total_collected'.tr,
                      '৳${totalPaid.toStringAsFixed(0)}',
                      UColors.profitGreen,
                    ),
                  ),
                  Container(width: 1, height: 35, color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                  Expanded(
                    child: _buildSummaryColumn(
                      'total_unpaid'.tr,
                      '৳${totalDue.toStringAsFixed(0)}',
                      UColors.lossRed,
                    ),
                  ),
                ],
              ),
            );
          }),

          // Search & Filter Row
          USearchInputField(
            controller: searchController,
            onChanged: (val) => setState(() => searchQuery = val.trim().toLowerCase()),
            hintText: 'search_hint'.tr,
            margin: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 2.0),
          ),
          const SizedBox(height: 6),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                _buildFilterChip('all', 'tab_all'.tr),
                _buildFilterChip('due', 'filter_due'.tr),
                _buildFilterChip('paid', 'filter_clear'.tr),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Invoices List
          Expanded(
            child: Obx(() {
              List<InvoiceModel> list = controller.allInvoices.toList();

              // Apply Search
              if (searchQuery.isNotEmpty) {
                list = list.where((i) {
                  return i.clientName.toLowerCase().contains(searchQuery) ||
                      i.id.toLowerCase().contains(searchQuery) ||
                      i.itemName.toLowerCase().contains(searchQuery) ||
                      i.deliverySite.toLowerCase().contains(searchQuery) ||
                      i.truckNumber.toLowerCase().contains(searchQuery);
                }).toList();
              }

              // Apply Filter
              if (selectedFilter == 'due') {
                list = list.where((i) => i.remainingDue > 0).toList();
              } else if (selectedFilter == 'paid') {
                list = list.where((i) => i.remainingDue <= 0).toList();
              }

              if (list.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Iconsax.receipt_item, size: 54, color: Colors.grey),
                      const SizedBox(height: 12),
                      Text(
                        'no_data'.tr,
                        style: const TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: UColors.profitGreen,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => Get.to(() => const CreateInvoiceScreen()),
                        icon: const Icon(Iconsax.add, color: Colors.white, size: 18),
                        label: Text('quick_create_bill'.tr, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final invoice = list[index];
                  final isPaid = invoice.remainingDue <= 0;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isLight ? Colors.grey.shade200 : UColors.borderDark,
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        controller.currentInvoice.value = invoice;
                        controller.currentInvoiceId = invoice.id;
                        Get.to(() => InvoicePreviewScreen(invoiceOverride: invoice));
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Card Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      invoice.id,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: UColors.accentBlue),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: isPaid
                                            ? UColors.profitGreen.withValues(alpha: 0.1)
                                            : UColors.lossRed.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isPaid ? 'clear_badge'.tr : 'due_badge'.tr,
                                        style: TextStyle(
                                          color: isPaid ? UColors.profitGreen : UColors.lossRed,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                IconButton(
                                  icon: const Icon(Iconsax.trash, size: 18, color: Colors.grey),
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  tooltip: 'চালান ডিলিট করুন',
                                  onPressed: () => _showDeleteInvoiceDialog(context, invoice),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            // Client Name & Date
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    invoice.clientName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                  ),
                                ),
                                Text(
                                  '${invoice.date.day}/${invoice.date.month}/${invoice.date.year}',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                ),
                              ],
                            ),
                            if (invoice.deliverySite.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  const Icon(Iconsax.location, size: 12, color: Colors.grey),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      invoice.deliverySite,
                                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 6),

                            // Item & Specs
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: isLight ? Colors.grey.shade50 : UColors.surfaceDark,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${invoice.itemName} (${invoice.quantity.toStringAsFixed(1)} ${invoice.unitType})',
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Text(
                                    '${invoice.truckCount} গাড়ি',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Amounts
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${'subtotal'.tr}: ৳${invoice.grandTotal.toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    Text('${'paid_amount'.tr}: ৳${invoice.paidAmount.toStringAsFixed(0)}',
                                        style: const TextStyle(fontSize: 12, color: UColors.profitGreen, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('remaining_due'.tr, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                    Text(
                                      '৳${invoice.remainingDue.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: invoice.remainingDue > 0 ? UColors.lossRed : UColors.profitGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: 16),

                            // If due remaining, show Collect Due Payment button
                            if (invoice.remainingDue > 0) ...[
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: UColors.profitGreen,
                                    padding: const EdgeInsets.symmetric(vertical: 9),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    elevation: 0,
                                  ),
                                  onPressed: () => _showCollectDueModal(context, invoice),
                                  icon: const Icon(Iconsax.wallet_add, size: 16, color: Colors.white),
                                  label: Text(
                                    'টাকা জমা নিন (৳${invoice.remainingDue.toStringAsFixed(0)} বাকি)',
                                    style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],

                            // Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      side: const BorderSide(color: UColors.profitGreen),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onPressed: () {
                                      controller.currentInvoice.value = invoice;
                                      controller.currentInvoiceId = invoice.id;
                                      Get.to(() => InvoicePreviewScreen(invoiceOverride: invoice));
                                    },
                                    icon: const Icon(Iconsax.document_text, size: 16, color: UColors.profitGreen),
                                    label: Text(
                                      'invoice_preview_title'.tr,
                                      style: const TextStyle(fontSize: 12, color: UColors.profitGreen, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF25D366),
                                      padding: const EdgeInsets.symmetric(vertical: 8),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      elevation: 0,
                                    ),
                                    onPressed: () async {
                                      await WhatsAppHelper.sendInvoiceMemo(
                                        phone: invoice.clientPhone,
                                        clientName: invoice.clientName,
                                        invoiceNumber: invoice.id,
                                        itemName: invoice.itemName,
                                        quantity: invoice.quantity,
                                        rate: invoice.rate,
                                        truckCount: invoice.truckCount,
                                        transportFare: invoice.totalTransportFare,
                                        grandTotal: invoice.grandTotal,
                                        paidAmount: invoice.paidAmount,
                                        dueAmount: invoice.remainingDue,
                                        unitType: invoice.unitType,
                                        deliverySite: invoice.deliverySite,
                                        truckNumber: invoice.truckNumber,
                                        driverName: invoice.driverName,
                                        unloadingCost: invoice.unloadingCost,
                                        discountAmount: invoice.discountAmount,
                                        memoLanguage: invoice.memoLanguage,
                                      );
                                    },
                                    icon: const FaIcon(FontAwesomeIcons.whatsapp, size: 16, color: Colors.white),
                                    label: const Text(
                                      'WhatsApp',
                                      style: TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: UColors.profitGreen,
        onPressed: () => Get.to(() => const CreateInvoiceScreen()),
        icon: const Icon(Iconsax.add, color: Colors.white),
        label: Text(
          'quick_create_bill'.tr,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildSummaryColumn(String title, String amount, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(amount, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildFilterChip(String key, String label) {
    final isSelected = selectedFilter == key;
    return GestureDetector(
      onTap: () => setState(() => selectedFilter = key),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? UColors.profitGreen.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? UColors.profitGreen : Colors.grey.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? UColors.profitGreen : Colors.grey,
          ),
        ),
      ),
    );
  }

  void _showDeleteInvoiceDialog(BuildContext context, InvoiceModel invoice) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Iconsax.warning_2, color: UColors.lossRed, size: 22),
            SizedBox(width: 8),
            Text('চালান ডিলিট করবেন?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'চালান #${invoice.id} ডিলিট করলে এর সাথে যুক্ত '
          '${invoice.paidAmount > 0 ? "নগদ জমা (৳${invoice.paidAmount.toStringAsFixed(0)}) " : ""}'
          '${invoice.remainingDue > 0 ? "ও গ্রাহকের বকেয়া (৳${invoice.remainingDue.toStringAsFixed(0)}) " : ""}'
          'হিসাব থেকে স্বয়ংক্রিয়ভাবে রোলব্যাক হয়ে যাবে।',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('cancel'.tr, style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: UColors.lossRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await controller.deleteInvoiceRecord(invoice);
              Get.snackbar(
                'ডিলিট সম্পন্ন',
                'চালান #${invoice.id} ও এর আর্থিক হিসাব সমন্বয় করা হয়েছে',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: UColors.lossRed,
                colorText: Colors.white,
              );
            },
            child: const Text('ডিলিট করুন', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showCollectDueModal(BuildContext context, InvoiceModel invoice) {
    final amountController = TextEditingController(text: invoice.remainingDue.toStringAsFixed(0));
    final noteController = TextEditingController();
    String paymentMethod = 'Cash';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 18,
                right: 18,
                top: 18,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Iconsax.wallet_add, color: UColors.profitGreen, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'বকেয়া টাকা জমা গ্রহণ',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  Text(
                    'গ্রাহক: ${invoice.clientName} · চালান #${invoice.id}',
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'মোট বকেয়া: ৳${invoice.remainingDue.toStringAsFixed(0)}',
                    style: const TextStyle(fontSize: 13, color: UColors.lossRed, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),

                  // Amount input
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'জমার পরিমাণ (টাকা) *',
                      prefixText: '৳ ',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Payment method dropdown
                  DropdownButtonFormField<String>(
                    initialValue: paymentMethod,
                    decoration: InputDecoration(
                      labelText: 'পেমেন্ট মেথড',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Cash', child: Text('Cash (নগদ)')),
                      DropdownMenuItem(value: 'bKash', child: Text('bKash')),
                      DropdownMenuItem(value: 'Nagad', child: Text('Nagad')),
                      DropdownMenuItem(value: 'Bank', child: Text('Bank Transfer')),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() => paymentMethod = val);
                      }
                    },
                  ),
                  const SizedBox(height: 12),

                  // Note input
                  TextField(
                    controller: noteController,
                    decoration: InputDecoration(
                      labelText: 'নোট বা মন্তব্য (ঐচ্ছিক)',
                      hintText: 'যেমন: সাইট থেকে নগদ জমা',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 18),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: UColors.profitGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
                        if (amt <= 0) {
                          Get.snackbar('ত্রুটি', 'সঠিক টাকার পরিমাণ লিখুন');
                          return;
                        }
                        if (amt > invoice.remainingDue) {
                          Get.snackbar('ত্রুটি', 'বকেয়ার চেয়ে বেশি টাকা গ্রহণ করা যাবে না');
                          return;
                        }

                        Navigator.pop(ctx);
                        await controller.collectDuePayment(
                          invoice: invoice,
                          paymentAmount: amt,
                          paymentMethod: paymentMethod,
                          note: noteController.text.trim(),
                        );
                      },
                      icon: const Icon(Iconsax.verify, color: Colors.white, size: 18),
                      label: const Text(
                        'জমা নিশ্চিত করুন',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

