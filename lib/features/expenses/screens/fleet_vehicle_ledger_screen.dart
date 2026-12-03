import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:finalcial_management/data/models/invoice_model.dart';
import 'package:finalcial_management/data/models/trip_expense_model.dart';
import 'package:finalcial_management/data/services/database_service.dart';
import 'package:finalcial_management/utils/constraints/u_colors.dart';
import 'add_trip_expense_screen.dart';

class FleetVehicleLedgerScreen extends StatefulWidget {
  const FleetVehicleLedgerScreen({super.key});

  @override
  State<FleetVehicleLedgerScreen> createState() => _FleetVehicleLedgerScreenState();
}

class _FleetVehicleLedgerScreenState extends State<FleetVehicleLedgerScreen> {
  final TextEditingController searchController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    final db = DatabaseService.instance;
    final allInvoices = db.getAllInvoices();
    final allExpenses = db.getAllTripExpenses();

    // Group vehicles and calculate profit & loss
    final Map<String, _VehicleStats> vehicleStatsMap = {};

    void ensureVehicle(String number, String driver) {
      final cleanNum = number.trim();
      if (cleanNum.isEmpty) return;
      vehicleStatsMap.putIfAbsent(
        cleanNum,
        () => _VehicleStats(vehicleNumber: cleanNum, primaryDriver: driver),
      );
      if (vehicleStatsMap[cleanNum]!.primaryDriver.isEmpty && driver.isNotEmpty) {
        vehicleStatsMap[cleanNum]!.primaryDriver = driver;
      }
    }

    // 1. Process Income from Invoices
    for (var inv in allInvoices) {
      if (inv.truckNumber.trim().isNotEmpty) {
        ensureVehicle(inv.truckNumber, inv.driverName);
        final stats = vehicleStatsMap[inv.truckNumber.trim()]!;
        stats.totalTrips += inv.truckCount;
        stats.totalIncome += inv.totalTransportFare;
        stats.relatedInvoices.add(inv);
      }
    }

    // 2. Process Expenses from Trip Expenses
    for (var exp in allExpenses) {
      if (exp.vehicleNumber.trim().isNotEmpty) {
        ensureVehicle(exp.vehicleNumber, exp.driverName);
        final stats = vehicleStatsMap[exp.vehicleNumber.trim()]!;
        stats.totalFuel += exp.fuelExpense;
        stats.totalToll += exp.tollExpense;
        stats.totalOther += exp.otherExpense;
        stats.relatedExpenses.add(exp);
      }
    }

    List<_VehicleStats> statsList = vehicleStatsMap.values.toList();
    if (searchQuery.isNotEmpty) {
      statsList = statsList.where((s) =>
          s.vehicleNumber.toLowerCase().contains(searchQuery) ||
          s.primaryDriver.toLowerCase().contains(searchQuery)).toList();
    }

    // Sort by net profit descending
    statsList.sort((a, b) => b.netProfit.compareTo(a.netProfit));

    final totalFleetIncome = statsList.fold<double>(0.0, (acc, s) => acc + s.totalIncome);
    final totalFleetExpense = statsList.fold<double>(0.0, (acc, s) => acc + s.totalExpenses);
    final netFleetProfit = totalFleetIncome - totalFleetExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'গাড়ি ও ট্রিপ লাভ-ক্ষতি খাতা',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Iconsax.gas_station, color: UColors.lossRed),
            tooltip: 'নতুন ট্রিপ খরচ',
            onPressed: () => Get.to(() => const AddTripExpenseScreen())?.then((_) => setState(() {})),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Fleet Overall Summary Card
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: isLight ? Colors.grey.shade200 : UColors.borderDark),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'মোট সচল গাড়ি: ${statsList.length} টি',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: netFleetProfit >= 0
                            ? UColors.profitGreen.withValues(alpha: 0.12)
                            : UColors.lossRed.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        netFleetProfit >= 0 ? 'নিট লাভজনক' : 'লোকসান',
                        style: TextStyle(
                          color: netFleetProfit >= 0 ? UColors.profitGreen : UColors.lossRed,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildMetricCol(
                        'মোট ট্রিপ আয়',
                        '৳${totalFleetIncome.toStringAsFixed(0)}',
                        UColors.profitGreen,
                      ),
                    ),
                    Container(width: 1, height: 35, color: isLight ? Colors.grey.shade200 : UColors.borderDark),
                    Expanded(
                      child: _buildMetricCol(
                        'মোট তেল/টোল খরচ',
                        '৳${totalFleetExpense.toStringAsFixed(0)}',
                        UColors.lossRed,
                      ),
                    ),
                    Container(width: 1, height: 35, color: isLight ? Colors.grey.shade200 : UColors.borderDark),
                    Expanded(
                      child: _buildMetricCol(
                        'নিট প্রফিট',
                        '৳${netFleetProfit.toStringAsFixed(0)}',
                        netFleetProfit >= 0 ? UColors.accentBlue : UColors.lossRed,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search Filter Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
            child: TextField(
              controller: searchController,
              onChanged: (val) => setState(() => searchQuery = val.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'গাড়ি বা ড্রাইভারের নাম খুঁজুন...',
                prefixIcon: const Icon(Iconsax.search_normal, size: 18),
                filled: true,
                fillColor: isLight ? Colors.grey.shade100 : UColors.surfaceDark,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: isLight ? Colors.grey.shade300 : UColors.borderDark),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 6),

          // Vehicles List
          Expanded(
            child: statsList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Iconsax.truck_fast, size: 52, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text(
                          'কোনো গাড়ির ট্রিপ বা খরচ এন্ট্রি পাওয়া যায়নি।',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        const SizedBox(height: 14),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: UColors.profitGreen,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => Get.to(() => const AddTripExpenseScreen())?.then((_) => setState(() {})),
                          icon: const Icon(Iconsax.add, color: Colors.white, size: 16),
                          label: const Text('নতুন ট্রিপ খরচ যোগ করুন', style: TextStyle(color: Colors.white)),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    itemCount: statsList.length,
                    itemBuilder: (context, index) {
                      final item = statsList[index];
                      final isProfitable = item.netProfit >= 0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isLight ? Colors.grey.shade200 : UColors.borderDark,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header: Vehicle & Status
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: UColors.accentBlue.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Iconsax.truck, color: UColors.accentBlue, size: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.vehicleNumber,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                        ),
                                        if (item.primaryDriver.isNotEmpty)
                                          Text(
                                            'ড্রাইভার: ${item.primaryDriver}',
                                            style: const TextStyle(fontSize: 11, color: Colors.grey),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: isProfitable
                                        ? UColors.profitGreen.withValues(alpha: 0.12)
                                        : UColors.lossRed.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isProfitable
                                        ? '+৳${item.netProfit.toStringAsFixed(0)} লাভ'
                                        : '-৳${item.netProfit.abs().toStringAsFixed(0)} লোকসান',
                                    style: TextStyle(
                                      color: isProfitable ? UColors.profitGreen : UColors.lossRed,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 18),

                            // Trip count & financials
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('মোট ট্রিপ', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                    Text(
                                      '${item.totalTrips} টি ট্রিপ',
                                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Text('ভাড়া বাবদ আয়', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                    Text(
                                      '৳${item.totalIncome.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: UColors.profitGreen,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text('তেল ও টোল খরচ', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                    Text(
                                      '৳${item.totalExpenses.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: UColors.lossRed,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Expense Breakdown Chips
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: isLight ? Colors.grey.shade50 : UColors.surfaceDark,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'তেল: ৳${item.totalFuel.toStringAsFixed(0)}',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                  Text(
                                    'টোল: ৳${item.totalToll.toStringAsFixed(0)}',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                  Text(
                                    'অন্যান্য: ৳${item.totalOther.toStringAsFixed(0)}',
                                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: UColors.profitGreen,
        onPressed: () => Get.to(() => const AddTripExpenseScreen())?.then((_) => setState(() {})),
        icon: const Icon(Iconsax.gas_station, color: Colors.white),
        label: const Text(
          'নতুন ট্রিপ খরচ যোগ',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildMetricCol(String title, String value, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 3),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}

class _VehicleStats {
  final String vehicleNumber;
  String primaryDriver;
  int totalTrips = 0;
  double totalIncome = 0.0;
  double totalFuel = 0.0;
  double totalToll = 0.0;
  double totalOther = 0.0;

  final List<InvoiceModel> relatedInvoices = [];
  final List<TripExpenseModel> relatedExpenses = [];

  _VehicleStats({
    required this.vehicleNumber,
    this.primaryDriver = '',
  });

  double get totalExpenses => totalFuel + totalToll + totalOther;
  double get netProfit => totalIncome - totalExpenses;
}

