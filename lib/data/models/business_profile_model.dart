class BusinessProfileModel {
  final String businessName;
  final String proprietorName;
  final String phone;
  final String address;
  final String tagline;
  final String bkashNumber;
  final String nagadNumber;
  final String bankDetails;

  BusinessProfileModel({
    required this.businessName,
    required this.proprietorName,
    required this.phone,
    required this.address,
    this.tagline = 'বালু, পাথর ও নির্মাণ সামগ্রী সরবরাহকারী',
    this.bkashNumber = '',
    this.nagadNumber = '',
    this.bankDetails = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'businessName': businessName,
      'proprietorName': proprietorName,
      'phone': phone,
      'address': address,
      'tagline': tagline,
      'bkashNumber': bkashNumber,
      'nagadNumber': nagadNumber,
      'bankDetails': bankDetails,
    };
  }

  factory BusinessProfileModel.fromMap(Map<String, dynamic> map) {
    return BusinessProfileModel(
      businessName: map['businessName'] ?? 'মেসার্স সততা এন্টারপ্রাইজ',
      proprietorName: map['proprietorName'] ?? 'প্রোপাইটর',
      phone: map['phone'] ?? '০১৭১১-০০০০০০',
      address: map['address'] ?? 'সিলেট সদর, সিলেট',
      tagline: map['tagline'] ?? 'বালু, পাথর ও নির্মাণ সামগ্রী সরবরাহকারী',
      bkashNumber: map['bkashNumber'] ?? '',
      nagadNumber: map['nagadNumber'] ?? '',
      bankDetails: map['bankDetails'] ?? '',
    );
  }

  BusinessProfileModel copyWith({
    String? businessName,
    String? proprietorName,
    String? phone,
    String? address,
    String? tagline,
    String? bkashNumber,
    String? nagadNumber,
    String? bankDetails,
  }) {
    return BusinessProfileModel(
      businessName: businessName ?? this.businessName,
      proprietorName: proprietorName ?? this.proprietorName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      tagline: tagline ?? this.tagline,
      bkashNumber: bkashNumber ?? this.bkashNumber,
      nagadNumber: nagadNumber ?? this.nagadNumber,
      bankDetails: bankDetails ?? this.bankDetails,
    );
  }
}

