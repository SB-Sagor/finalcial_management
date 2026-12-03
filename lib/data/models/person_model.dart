enum PersonType { client, employee }

class PersonModel {
  final String id;
  final String name;
  final String phone;
  final String projectOrRole; // Project name for clients, job title for employees
  final String? assignedTruckNumber; // Assigned vehicle/truck number for staff (optional)
  final double dueOrAdvanceAmount; // Outstanding due for clients, or advance salary for employees
  final PersonType type;
  final bool isNew;
  final DateTime createdAt;

  PersonModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.projectOrRole,
    this.assignedTruckNumber,
    required this.dueOrAdvanceAmount,
    required this.type,
    this.isNew = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Alias getter for phone number backward compatibility
  String get phoneNumber => phone;

  /// Generates two-letter initials from name (e.g. ABC Construction -> AC)
  String get initials {
    final cleanName = name.trim();
    if (cleanName.isEmpty) return 'NA';
    final parts = cleanName.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return cleanName.substring(0, cleanName.length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Generates subtitle string for UI display
  String get displaySubtitle {
    if (type == PersonType.client) {
      return projectOrRole;
    } else {
      return assignedTruckNumber != null && assignedTruckNumber!.isNotEmpty
          ? '$projectOrRole (Truck #$assignedTruckNumber)'
          : projectOrRole;
    }
  }

  /// Serializes instance to Map for database or local persistence
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'projectOrRole': projectOrRole,
      'assignedTruckNumber': assignedTruckNumber,
      'dueOrAdvanceAmount': dueOrAdvanceAmount,
      'type': type.name, // 'client' or 'employee'
      'isNew': isNew ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Deserializes Map/JSON into a PersonModel instance
  factory PersonModel.fromMap(Map<String, dynamic> map) {
    return PersonModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      projectOrRole: map['projectOrRole'] ?? '',
      assignedTruckNumber: map['assignedTruckNumber'],
      dueOrAdvanceAmount: (map['dueOrAdvanceAmount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] == 'employee' ? PersonType.employee : PersonType.client,
      isNew: map['isNew'] == 1 || map['isNew'] == true,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  /// Returns a copy of the model with updated fields (Clean Code Best Practice)
  PersonModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? projectOrRole,
    String? assignedTruckNumber,
    double? dueOrAdvanceAmount,
    PersonType? type,
    bool? isNew,
    DateTime? createdAt,
  }) {
    return PersonModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      projectOrRole: projectOrRole ?? this.projectOrRole,
      assignedTruckNumber: assignedTruckNumber ?? this.assignedTruckNumber,
      dueOrAdvanceAmount: dueOrAdvanceAmount ?? this.dueOrAdvanceAmount,
      type: type ?? this.type,
      isNew: isNew ?? this.isNew,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Bracket operator support for safe backward compatibility
  dynamic operator [](String key) {
    switch (key) {
      case 'id': return id;
      case 'name': return name;
      case 'phone': return phone;
      case 'sub': return displaySubtitle;
      case 'project': return projectOrRole;
      case 'projectOrRole': return projectOrRole;
      case 'initials': return initials;
      case 'due': return dueOrAdvanceAmount.toInt();
      case 'dueAmount': return '৳${dueOrAdvanceAmount.toInt()}';
      case 'advance': return dueOrAdvanceAmount.toInt();
      case 'dueOrAdvanceAmount': return dueOrAdvanceAmount;
      case 'type': return type == PersonType.client ? 'client' : 'employee';
      case 'isNew': return isNew;
      case 'assignedTruckNumber': return assignedTruckNumber;
      default: return null;
    }
  }
}
