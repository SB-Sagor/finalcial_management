class InvoiceModel {
  final String id;
  final String? clientId;
  final String clientName;
  final String clientPhone;
  final String deliverySite;
  final String truckNumber;
  final String driverName;
  final String itemName;
  final String unitType;
  final double rate;
  final double quantity; // CFT, Ton, Pcs, etc.
  final int truckCount;
  final double perTruckFare;
  final double unloadingCost;
  final double discountAmount;
  final double paidAmount;
  final String paymentMethod;
  final String cftMeasurementDetails;
  final String memoLanguage; // 'bn' or 'en'
  final DateTime date;

  InvoiceModel({
    required this.id,
    this.clientId,
    required this.clientName,
    this.clientPhone = '',
    this.deliverySite = '',
    this.truckNumber = '',
    this.driverName = '',
    required this.itemName,
    this.unitType = 'CFT',
    required this.rate,
    required this.quantity,
    this.truckCount = 1,
    this.perTruckFare = 0.0,
    this.unloadingCost = 0.0,
    this.discountAmount = 0.0,
    this.paidAmount = 0.0,
    this.paymentMethod = 'Cash',
    this.cftMeasurementDetails = '',
    this.memoLanguage = 'bn',
    DateTime? date,
  }) : date = date ?? DateTime.now();

  /// Total transport/vehicle carriage fare (truckCount * perTruckFare)
  double get totalTransportFare => truckCount * perTruckFare;

  /// Material total price (rate * quantity)
  double get materialsTotal => rate * quantity;

  /// Subtotal before discount
  double get subTotalBeforeDiscount => materialsTotal + totalTransportFare + unloadingCost;

  /// Grand total after discount
  double get grandTotal => (subTotalBeforeDiscount - discountAmount).clamp(0.0, double.infinity);

  /// Remaining unpaid balance
  double get remainingDue => (grandTotal - paidAmount).clamp(0.0, double.infinity);

  /// Invoice payment status ('PAID', 'PARTIAL', 'DUE')
  String get status {
    if (remainingDue <= 0) return 'PAID';
    if (paidAmount > 0) return 'PARTIAL';
    return 'DUE';
  }

  InvoiceModel copyWith({
    String? id,
    String? clientId,
    String? clientName,
    String? clientPhone,
    String? deliverySite,
    String? truckNumber,
    String? driverName,
    String? itemName,
    String? unitType,
    double? rate,
    double? quantity,
    int? truckCount,
    double? perTruckFare,
    double? unloadingCost,
    double? discountAmount,
    double? paidAmount,
    String? paymentMethod,
    String? cftMeasurementDetails,
    String? memoLanguage,
    DateTime? date,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      clientPhone: clientPhone ?? this.clientPhone,
      deliverySite: deliverySite ?? this.deliverySite,
      truckNumber: truckNumber ?? this.truckNumber,
      driverName: driverName ?? this.driverName,
      itemName: itemName ?? this.itemName,
      unitType: unitType ?? this.unitType,
      rate: rate ?? this.rate,
      quantity: quantity ?? this.quantity,
      truckCount: truckCount ?? this.truckCount,
      perTruckFare: perTruckFare ?? this.perTruckFare,
      unloadingCost: unloadingCost ?? this.unloadingCost,
      discountAmount: discountAmount ?? this.discountAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      cftMeasurementDetails: cftMeasurementDetails ?? this.cftMeasurementDetails,
      memoLanguage: memoLanguage ?? this.memoLanguage,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientId': clientId,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'deliverySite': deliverySite,
      'truckNumber': truckNumber,
      'driverName': driverName,
      'itemName': itemName,
      'unitType': unitType,
      'rate': rate,
      'quantity': quantity,
      'truckCount': truckCount,
      'perTruckFare': perTruckFare,
      'unloadingCost': unloadingCost,
      'discountAmount': discountAmount,
      'paidAmount': paidAmount,
      'paymentMethod': paymentMethod,
      'cftMeasurementDetails': cftMeasurementDetails,
      'memoLanguage': memoLanguage,
      'date': date.toIso8601String(),
    };
  }

  factory InvoiceModel.fromMap(Map<String, dynamic> map) {
    return InvoiceModel(
      id: map['id'] ?? '',
      clientId: map['clientId'],
      clientName: map['clientName'] ?? '',
      clientPhone: map['clientPhone'] ?? '',
      deliverySite: map['deliverySite'] ?? '',
      truckNumber: map['truckNumber'] ?? '',
      driverName: map['driverName'] ?? '',
      itemName: map['itemName'] ?? '',
      unitType: map['unitType'] ?? 'CFT',
      rate: (map['rate'] as num?)?.toDouble() ?? 0.0,
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0.0,
      truckCount: (map['truckCount'] as num?)?.toInt() ?? 1,
      perTruckFare: (map['perTruckFare'] as num?)?.toDouble() ?? 0.0,
      unloadingCost: (map['unloadingCost'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (map['discountAmount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (map['paidAmount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: map['paymentMethod'] ?? 'Cash',
      cftMeasurementDetails: map['cftMeasurementDetails'] ?? '',
      memoLanguage: map['memoLanguage'] ?? 'bn',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
    );
  }
}
