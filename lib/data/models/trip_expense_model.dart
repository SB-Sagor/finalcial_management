class TripExpenseModel {
  final String id;
  final String vehicleNumber;
  final String driverName;
  final double fuelExpense;
  final double tollExpense;
  final double otherExpense;
  final String paymentMethod;
  final DateTime date;

  TripExpenseModel({
    required this.id,
    required this.vehicleNumber,
    required this.driverName,
    required this.fuelExpense,
    required this.tollExpense,
    required this.otherExpense,
    this.paymentMethod = 'Cash',
    DateTime? date,
  }) : date = date ?? DateTime.now();

  /// Computed total trip expense (fuel + toll + other)
  double get totalExpense => fuelExpense + tollExpense + otherExpense;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleNumber': vehicleNumber,
      'driverName': driverName,
      'fuelExpense': fuelExpense,
      'tollExpense': tollExpense,
      'otherExpense': otherExpense,
      'paymentMethod': paymentMethod,
      'date': date.toIso8601String(),
    };
  }

  factory TripExpenseModel.fromMap(Map<String, dynamic> map) {
    return TripExpenseModel(
      id: map['id'] ?? '',
      vehicleNumber: map['vehicleNumber'] ?? '',
      driverName: map['driverName'] ?? '',
      fuelExpense: (map['fuelExpense'] as num?)?.toDouble() ?? 0.0,
      tollExpense: (map['tollExpense'] as num?)?.toDouble() ?? 0.0,
      otherExpense: (map['otherExpense'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: map['paymentMethod'] ?? 'Cash',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
    );
  }
}

