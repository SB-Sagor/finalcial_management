enum TransactionType { cashIn, cashOut }

class TransactionModel {
  final String id;
  final String? personId;
  final String title; // e.g., 'ABC Construction' or Driver's Name
  final TransactionType type; // cashIn (collection/revenue) or cashOut (expense)
  final String category; // e.g., Sand Supply Collection, Fuel, Toll Bill
  final double amount;
  final String paymentMethod; // Cash, bKash, Bank, Nagad, etc.
  final DateTime date;
  final String? note; // Additional details or notes

  TransactionModel({
    required this.id,
    this.personId,
    required this.title,
    required this.type,
    required this.category,
    required this.amount,
    this.paymentMethod = 'Cash',
    DateTime? date,
    this.note,
  }) : date = date ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'personId': personId,
      'title': title,
      'type': type == TransactionType.cashIn ? 'cash_in' : 'cash_out',
      'category': category,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] ?? '',
      personId: map['personId'],
      title: map['title'] ?? '',
      type: map['type'] == 'cash_out'
          ? TransactionType.cashOut
          : TransactionType.cashIn,
      category: map['category'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: map['paymentMethod'] ?? 'Cash',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      note: map['note'],
    );
  }

  /// Bracket operator support for safe backward compatibility
  dynamic operator [](String key) {
    switch (key) {
      case 'id': return id;
      case 'title': return title;
      case 'type': return type == TransactionType.cashIn ? 'cash_in' : 'cash_out';
      case 'category': return category;
      case 'amount': return amount;
      case 'method': return paymentMethod;
      case 'paymentMethod': return paymentMethod;
      case 'date': return '${date.day} ${_monthName(date.month)} ${date.year}';
      case 'note': return note;
      default: return null;
    }
  }

  static String _monthName(int month) {
    const months = ['জানু', 'ফেব্রু', 'মার্চ', 'এপ্রিল', 'মে', 'জুন', 'জুলাই', 'আগস্ট', 'সেপ্টে', 'অক্টো', 'নভে', 'ডিসে'];
    return (month >= 1 && month <= 12) ? months[month - 1] : '';
  }
}
