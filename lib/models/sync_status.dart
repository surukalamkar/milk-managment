enum SyncState { synced, pending, failed }

class SyncStatus {
  final String id;
  final String entityId;
  final String entityType;
  final SyncState state;
  final String? error;
  final DateTime lastAttempt;
  final int retryCount;
  final DateTime createdAt;

  SyncStatus({
    required this.id,
    required this.entityId,
    required this.entityType,
    required this.state,
    this.error,
    DateTime? lastAttempt,
    this.retryCount = 0,
    DateTime? createdAt,
  })  : lastAttempt = lastAttempt ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now();

  factory SyncStatus.fromMap(Map<String, dynamic> map) {
    return SyncStatus(
      id: map['id'] as String,
      entityId: map['entityId'] as String,
      entityType: map['entityType'] as String,
      state: SyncState.values.byName(map['state'] as String? ?? 'pending'),
      error: map['error'] as String?,
      lastAttempt: map['lastAttempt'] is String
          ? DateTime.parse(map['lastAttempt'] as String)
          : DateTime.now(),
      retryCount: map['retryCount'] as int? ?? 0,
      createdAt: map['createdAt'] is String
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'entityId': entityId,
      'entityType': entityType,
      'state': state.name,
      'error': error,
      'lastAttempt': lastAttempt.toIso8601String(),
      'retryCount': retryCount,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  SyncStatus copyWith({
    String? id,
    String? entityId,
    String? entityType,
    SyncState? state,
    String? error,
    DateTime? lastAttempt,
    int? retryCount,
    DateTime? createdAt,
  }) {
    return SyncStatus(
      id: id ?? this.id,
      entityId: entityId ?? this.entityId,
      entityType: entityType ?? this.entityType,
      state: state ?? this.state,
      error: error ?? this.error,
      lastAttempt: lastAttempt ?? this.lastAttempt,
      retryCount: retryCount ?? this.retryCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
