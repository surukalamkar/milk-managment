import 'package:flutter/foundation.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/services/index.dart';
import 'package:uuid/uuid.dart';

class MilkEntryProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();

  List<MilkEntry> _entries = [];
  bool _isLoading = false;
  String? _error;

  List<MilkEntry> get entries => _entries;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadEntriesByVendor(String vendorId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _entries = await _dbService.getMilkEntriesByVendor(vendorId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEntriesByDate(DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _entries = await _dbService.getMilkEntriesByDate(date);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadEntriesByDateRange(DateTime start, DateTime end) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _entries = await _dbService.getMilkEntriesInDateRange(start, end);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addEntry(MilkEntry entry) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Ensure database is initialized
      await _dbService.initialize();
      final newEntry = MilkEntry(
        id: const Uuid().v4(),
        vendorId: entry.vendorId,
        milkType: entry.milkType,
        liters: entry.liters,
        pricePerLiter: entry.pricePerLiter,
        totalAmount: entry.totalAmount,
        entryDate: entry.entryDate,
        session: entry.session,
        notes: entry.notes,
        lastModified: DateTime.now(),
      );

      await _dbService.insertMilkEntry(newEntry);

      final syncStatus = SyncStatus(
        id: const Uuid().v4(),
        entityId: newEntry.id,
        entityType: 'milk_entry',
        state: SyncState.pending,
      );
      await _dbService.insertSyncStatus(syncStatus);

      try {
        await _firebaseService.uploadMilkEntry(newEntry);
      } catch (e) {
      }

      _entries.add(newEntry);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _getUserFriendlyErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEntry(MilkEntry entry) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updated = entry.copyWith(
        updatedAt: DateTime.now(),
        lastModified: DateTime.now(),
      );

      await _dbService.updateMilkEntry(updated);

      final syncStatus = SyncStatus(
        id: const Uuid().v4(),
        entityId: entry.id,
        entityType: 'milk_entry',
        state: SyncState.pending,
      );
      await _dbService.insertSyncStatus(syncStatus);

      try {
        await _firebaseService.uploadMilkEntry(updated);
      } catch (e) {
      }

      final index = _entries.indexWhere((e) => e.id == entry.id);
      if (index >= 0) {
        _entries[index] = updated;
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEntry(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _dbService.deleteMilkEntry(id);

      final syncStatus = SyncStatus(
        id: const Uuid().v4(),
        entityId: id,
        entityType: 'milk_entry',
        state: SyncState.pending,
      );
      await _dbService.insertSyncStatus(syncStatus);

      try {
        await _firebaseService.deleteMilkEntryFromFirestore(id);
      } catch (e) {
      }

      _entries.removeWhere((e) => e.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> syncEntries() async {
    try {
      await _firebaseService.fetchMilkEntriesFromFirestore();
      await loadEntriesByDateRange(
        DateTime.now().subtract(const Duration(days: 30)),
        DateTime.now(),
      );
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  double getTotalLiters() {
    return _entries.fold(0.0, (sum, entry) => sum + entry.liters);
  }

  double getTotalAmount() {
    return _entries.fold(0.0, (sum, entry) => sum + entry.totalAmount);
  }

  Map<MilkType, double> getLitersByType() {
    final map = <MilkType, double>{};
    for (var entry in _entries) {
      map[entry.milkType] = (map[entry.milkType] ?? 0.0) + entry.liters;
    }
    return map;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  String _getUserFriendlyErrorMessage(dynamic error) {
    final errorString = error.toString().toLowerCase();

    if (errorString.contains('database') || errorString.contains('sqlite')) {
      return 'Database error. Please try again or restart the app.';
    } else if (errorString.contains('network') || errorString.contains('connection')) {
      return 'Network error. Please check your internet connection.';
    } else if (errorString.contains('permission') || errorString.contains('access')) {
      return 'Permission error. Please check app permissions.';
    } else {
      return 'An unexpected error occurred. Please try again.';
    }
  }
}
