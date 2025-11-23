import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/services/index.dart';
import 'package:uuid/uuid.dart';

class MilkEntryState {
  final List<MilkEntry> entries;
  final bool isLoading;
  final String? error;

  MilkEntryState({
    this.entries = const [],
    this.isLoading = false,
    this.error,
  });

  MilkEntryState copyWith({
    List<MilkEntry>? entries,
    bool? isLoading,
    String? error,
  }) {
    return MilkEntryState(
      entries: entries ?? this.entries,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  double getTotalLiters() {
    return entries.fold(0.0, (sum, entry) => sum + entry.liters);
  }

  double getTotalAmount() {
    return entries.fold(0.0, (sum, entry) => sum + entry.totalAmount);
  }

  Map<MilkType, double> getLitersByType() {
    final map = <MilkType, double>{};
    for (var entry in entries) {
      map[entry.milkType] = (map[entry.milkType] ?? 0.0) + entry.liters;
    }
    return map;
  }
}

class MilkEntryNotifier extends StateNotifier<MilkEntryState> {
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();

  MilkEntryNotifier() : super(MilkEntryState());

  Future<void> loadEntriesByVendor(String vendorId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final entries = await _dbService.getMilkEntriesByVendor(vendorId);
      state = state.copyWith(entries: entries, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadEntriesByDate(DateTime date) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final entries = await _dbService.getMilkEntriesByDate(date);
      state = state.copyWith(entries: entries, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadEntriesByDateRange(DateTime start, DateTime end) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final entries = await _dbService.getMilkEntriesInDateRange(start, end);
      state = state.copyWith(entries: entries, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<bool> addEntry(MilkEntry entry) async {
    state = state.copyWith(isLoading: true, error: null);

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

      final updatedEntries = [...state.entries, newEntry];
      state = state.copyWith(entries: updatedEntries, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: _getUserFriendlyErrorMessage(e), isLoading: false);
      return false;
    }
  }

  Future<bool> updateEntry(MilkEntry entry) async {
    state = state.copyWith(isLoading: true, error: null);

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

      final updatedEntries = state.entries.map((e) => e.id == entry.id ? updated : e).toList();
      state = state.copyWith(entries: updatedEntries, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<bool> deleteEntry(String id) async {
    state = state.copyWith(isLoading: true, error: null);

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

      final updatedEntries = state.entries.where((e) => e.id != id).toList();
      state = state.copyWith(entries: updatedEntries, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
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
      state = state.copyWith(error: e.toString());
    }
  }

  double getTotalLiters() {
    return state.entries.fold(0.0, (sum, entry) => sum + entry.liters);
  }

  double getTotalAmount() {
    return state.entries.fold(0.0, (sum, entry) => sum + entry.totalAmount);
  }

  Map<MilkType, double> getLitersByType() {
    final map = <MilkType, double>{};
    for (var entry in state.entries) {
      map[entry.milkType] = (map[entry.milkType] ?? 0.0) + entry.liters;
    }
    return map;
  }

  void clearError() {
    state = state.copyWith(error: null);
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

final milkEntryProvider = StateNotifierProvider<MilkEntryNotifier, MilkEntryState>((ref) {
  return MilkEntryNotifier();
});
