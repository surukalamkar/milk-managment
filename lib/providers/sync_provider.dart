import 'package:flutter/foundation.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/services/index.dart';

class SyncProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();
  final ConnectivityService _connectivityService = ConnectivityService();

  bool _isOnline = false;
  bool _isSyncing = false;
  int _pendingCount = 0;
  int _failedCount = 0;

  bool get isOnline => _isOnline;
  bool get isSyncing => _isSyncing;
  int get pendingCount => _pendingCount;
  int get failedCount => _failedCount;

  SyncProvider() {
    _initializeConnectivity();
  }

  void _initializeConnectivity() {
    _connectivityService.connectivityStream.listen((isOnline) {
      _isOnline = isOnline;
      notifyListeners();
      if (isOnline) {
        syncAll();
      }
    });
  }

  Future<void> updateSyncStatus() async {
    final pending = await _dbService.getPendingSyncStatus();
    final failed = await _dbService.getFailedSyncStatus();

    _pendingCount = pending.length;
    _failedCount = failed.length;
    notifyListeners();
  }

  Future<void> syncAll() async {
    if (_isSyncing) return;

    _isSyncing = true;
    notifyListeners();

    try {
      await _firebaseService.syncAllPendingData();
      await updateSyncStatus();
    } catch (e) {
      notifyListeners();
    } finally {
      _isSyncing = false;
      notifyListeners();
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
