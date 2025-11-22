import 'package:uuid/uuid.dart';

enum MilkType { cow, buffalo, goat }
enum Session { morning, evening }

class MilkEntry {
  final String id;
  final String vendorId;
  final MilkType milkType;
  final double liters;
  final double pricePerLiter;
  final double totalAmount;
  final DateTime entryDate;
  final Session? session;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastModified;
  final String notes;

  MilkEntry({
    String? id,
    required this.vendorId,
    required this.milkType,
    required this.liters,
    required this.pricePerLiter,
    required this.totalAmount,
    required this.entryDate,
    this.session,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastModified,
    this.notes = '',
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        lastModified = lastModified ?? DateTime.now();

  factory MilkEntry.fromMap(Map<String, dynamic> map) {
    return MilkEntry(
      id: map['id'] as String,
      vendorId: map['vendorId'] as String,
      milkType: MilkType.values.byName(map['milkType'] as String? ?? 'cow'),
      liters: (map['liters'] as num?)?.toDouble() ?? 0.0,
      pricePerLiter: (map['pricePerLiter'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (map['totalAmount'] as num?)?.toDouble() ?? 0.0,
      entryDate: map['entryDate'] is String
          ? DateTime.parse(map['entryDate'] as String)
          : DateTime.now(),
      session: map['session'] != null
          ? Session.values.byName(map['session'] as String)
          : null,
      createdAt: map['createdAt'] is String
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
      updatedAt: map['updatedAt'] is String
          ? DateTime.parse(map['updatedAt'] as String)
          : DateTime.now(),
      lastModified: map['lastModified'] is String
          ? DateTime.parse(map['lastModified'] as String)
          : DateTime.now(),
      notes: map['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vendorId': vendorId,
      'milkType': milkType.name,
      'liters': liters,
      'pricePerLiter': pricePerLiter,
      'totalAmount': totalAmount,
      'entryDate': entryDate.toIso8601String(),
      'session': session?.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
      'notes': notes,
    };
  }

  MilkEntry copyWith({
    String? id,
    String? vendorId,
    MilkType? milkType,
    double? liters,
    double? pricePerLiter,
    double? totalAmount,
    DateTime? entryDate,
    Session? session,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastModified,
    String? notes,
  }) {
    return MilkEntry(
      id: id ?? this.id,
      vendorId: vendorId ?? this.vendorId,
      milkType: milkType ?? this.milkType,
      liters: liters ?? this.liters,
      pricePerLiter: pricePerLiter ?? this.pricePerLiter,
      totalAmount: totalAmount ?? this.totalAmount,
      entryDate: entryDate ?? this.entryDate,
      session: session ?? this.session,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastModified: lastModified ?? this.lastModified,
      notes: notes ?? this.notes,
    );
  }
}
