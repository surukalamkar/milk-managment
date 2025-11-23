import 'package:uuid/uuid.dart';

class Vendor {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String accountNumber;
  final String bankName;
  final double cowRate;
  final double buffaloRate;
  final double goatRate;
  final double totalLiters;
  final double totalAmount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastModified;

  Vendor({
    String? id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.accountNumber,
    required this.bankName,
    this.cowRate = 0.0,
    this.buffaloRate = 0.0,
    this.goatRate = 0.0,
    this.totalLiters = 0.0,
    this.totalAmount = 0.0,
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastModified,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        lastModified = lastModified ?? DateTime.now();

  factory Vendor.fromMap(Map<String, dynamic> map) {
    return Vendor(
      id: map['id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String,
      email: map['email'] as String,
      address: map['address'] as String,
      accountNumber: map['accountNumber'] as String,
      bankName: map['bankName'] as String,
      cowRate: (map['cowRate'] as num?)?.toDouble() ?? 0.0,
      buffaloRate: (map['buffaloRate'] as num?)?.toDouble() ?? 0.0,
      goatRate: (map['goatRate'] as num?)?.toDouble() ?? 0.0,
      totalLiters: (map['totalLiters'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      isActive: map['isActive'] is bool ? map['isActive'] as bool : (map['isActive'] as int? ?? 1) == 1,
      createdAt: map['createdAt'] is String
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] is String
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
      lastModified: map['lastModified'] is String
          ? DateTime.parse(map['lastModified'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'address': address,
      'accountNumber': accountNumber,
      'bankName': bankName,
      'cowRate': cowRate,
      'buffaloRate': buffaloRate,
      'goatRate': goatRate,
      'totalLiters': totalLiters,
      'totalAmount': totalAmount,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
    };
  }

  Vendor copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? accountNumber,
    String? bankName,
    double? cowRate,
    double? buffaloRate,
    double? goatRate,
    double? totalLiters,
    double? totalAmount,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastModified,
  }) {
    return Vendor(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      accountNumber: accountNumber ?? this.accountNumber,
      bankName: bankName ?? this.bankName,
      cowRate: cowRate ?? this.cowRate,
      buffaloRate: buffaloRate ?? this.buffaloRate,
      goatRate: goatRate ?? this.goatRate,
      totalLiters: totalLiters ?? this.totalLiters,
      totalAmount: totalAmount ?? this.totalAmount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastModified: lastModified ?? this.lastModified,
    );
  }
}
