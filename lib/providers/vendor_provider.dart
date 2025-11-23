import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/services/index.dart';
import 'package:uuid/uuid.dart';

class VendorState {
  final List<Vendor> vendors;
  final bool isLoading;
  final String? error;

  VendorState({
    this.vendors = const [],
    this.isLoading = false,
    this.error,
  });

  VendorState copyWith({
    List<Vendor>? vendors,
    bool? isLoading,
    String? error,
  }) {
    return VendorState(
      vendors: vendors ?? this.vendors,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  Vendor? getVendorById(String id) {
    try {
      return vendors.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }
}

class VendorNotifier extends StateNotifier<VendorState> {
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();

  VendorNotifier() : super(VendorState());

  Future<void> loadVendors() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      var vendors = await _dbService.getAllVendors();
      print('Loaded ${vendors.length} vendors from local database');

      // If no local vendors found, try to fetch from Firestore
      if (vendors.isEmpty) {
        print('No local vendors found, fetching from Firestore...');
        try {
          await _firebaseService.fetchVendorsFromFirestore();
          vendors = await _dbService.getAllVendors();
          print('After Firestore fetch, loaded ${vendors.length} vendors from local database');
        } catch (e) {
          print('Failed to fetch vendors from Firestore: $e');
          // If Firestore fetch fails, continue with empty list
          // This allows the app to work offline
        }
      }

      state = state.copyWith(vendors: vendors, isLoading: false);
    } catch (e) {
      print('Error loading vendors: $e');
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<bool> addVendor(Vendor vendor) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final newVendor = Vendor(
        id: const Uuid().v4(),
        name: vendor.name,
        phone: vendor.phone,
        email: vendor.email,
        address: vendor.address,
        accountNumber: vendor.accountNumber,
        bankName: vendor.bankName,
        cowRate: vendor.cowRate,
        buffaloRate: vendor.buffaloRate,
        goatRate: vendor.goatRate,
        totalLiters: 0.0,
        totalAmount: 0.0,
        isActive: true,
        lastModified: DateTime.now(),
      );

      await _dbService.insertVendor(newVendor);
      print('Vendor added to local database: ${newVendor.name} (ID: ${newVendor.id})');

      final syncStatus = SyncStatus(
        id: const Uuid().v4(),
        entityId: newVendor.id,
        entityType: 'vendor',
        state: SyncState.pending,
      );
      await _dbService.insertSyncStatus(syncStatus);

      try {
        await _firebaseService.uploadVendor(newVendor);
        print('Vendor uploaded to Firestore: ${newVendor.name}');
      } catch (e) {
        print('Failed to upload vendor to Firestore: $e');
      }

      final updatedVendors = [...state.vendors, newVendor];
      print('Vendor added to provider list. Total vendors: ${updatedVendors.length}');
      state = state.copyWith(vendors: updatedVendors, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<bool> updateVendor(Vendor vendor) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final updated = vendor.copyWith(
        updatedAt: DateTime.now(),
        lastModified: DateTime.now(),
      );

      await _dbService.updateVendor(updated);

      final syncStatus = SyncStatus(
        id: const Uuid().v4(),
        entityId: vendor.id,
        entityType: 'vendor',
        state: SyncState.pending,
      );
      await _dbService.insertSyncStatus(syncStatus);

      try {
        await _firebaseService.uploadVendor(updated);
      } catch (e) {
      }

      final updatedVendors = state.vendors.map((v) => v.id == vendor.id ? updated : v).toList();
      state = state.copyWith(vendors: updatedVendors, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<bool> deleteVendor(String id) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _dbService.deleteVendor(id);

      final syncStatus = SyncStatus(
        id: const Uuid().v4(),
        entityId: id,
        entityType: 'vendor',
        state: SyncState.pending,
      );
      await _dbService.insertSyncStatus(syncStatus);

      try {
        await _firebaseService.deleteVendorFromFirestore(id);
      } catch (e) {
      }

      final updatedVendors = state.vendors.where((v) => v.id != id).toList();
      state = state.copyWith(vendors: updatedVendors, isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
      return false;
    }
  }

  Future<void> syncVendors() async {
    try {
      print('Starting vendor sync...');
      await _firebaseService.fetchVendorsFromFirestore();
      await loadVendors();
      print('Vendor sync completed. Total vendors: ${state.vendors.length}');
    } catch (e) {
      print('Error during vendor sync: $e');
      state = state.copyWith(error: e.toString());
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

final vendorProvider = StateNotifierProvider<VendorNotifier, VendorState>((ref) {
  return VendorNotifier();
});
