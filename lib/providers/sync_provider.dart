import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/services/index.dart';

class SyncProviderState {
  final bool isOnline;
  final bool isSyncing;
  final int pendingCount;
  final int failedCount;

  SyncProviderState({
    this.isOnline = false,
    this.isSyncing = false,
    this.pendingCount = 0,
    this.failedCount = 0,
  });

  SyncProviderState copyWith({
    bool? isOnline,
    bool? isSyncing,
    int? pendingCount,
    int? failedCount,
  }) {
    return SyncProviderState(
      isOnline: isOnline ?? this.isOnline,
      isSyncing: isSyncing ?? this.isSyncing,
      pendingCount: pendingCount ?? this.pendingCount,
      failedCount: failedCount ?? this.failedCount,
    );
  }
}

class SyncNotifier extends StateNotifier<SyncProviderState> {
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();
  final ConnectivityService _connectivityService = ConnectivityService();

  SyncNotifier() : super(SyncProviderState()) {
    _initializeConnectivity();
  }

  void _initializeConnectivity() {
    _connectivityService.connectivityStream.listen((isOnline) {
      state = state.copyWith(isOnline: isOnline);
      if (isOnline) {
        syncAll();
      }
    });
  }

  Future<void> updateSyncStatus() async {
    final pending = await _dbService.getPendingSyncStatus();
    final failed = await _dbService.getFailedSyncStatus();

    state = state.copyWith(
      pendingCount: pending.length,
      failedCount: failed.length,
    );
  }

  Future<void> syncAll() async {
    if (state.isSyncing) return;

    state = state.copyWith(isSyncing: true);

    try {
      await _firebaseService.syncAllPendingData();
      await updateSyncStatus();
    } catch (e) {
      // Error handling
    } finally {
      state = state.copyWith(isSyncing: false);
    }
  }

  Future<void> retrySyncFailed() async {
    final failed = await _dbService.getFailedSyncStatus();

    for (var syncStatus in failed) {
      final updated = syncStatus.copyWith(
        state: SyncState.pending,
        error: null,
      );
      await _dbService.updateSyncStatus(updated);
    }

    await syncAll();
  }

  SyncState? getSyncStateForEntity(String entityId, String entityType) {
    return null;
  }

  Future<List<Map<String, dynamic>>> getSyncLogs(String userId) async {
    return await _firebaseService.getSyncLogs(userId);
  }
}

final syncProvider = StateNotifierProvider<SyncNotifier, SyncProviderState>((ref) {
  return SyncNotifier();
});
