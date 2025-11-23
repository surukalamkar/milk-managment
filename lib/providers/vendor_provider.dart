import 'package:flutter/foundation.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/services/index.dart';
import 'package:uuid/uuid.dart';

class VendorProvider with ChangeNotifier {
  final DatabaseService _dbService = DatabaseService();
  final FirebaseService _firebaseService = FirebaseService();

  List<Vendor> _vendors = [];
  bool _isLoading = false;
  String? _error;

  List<Vendor> get vendors => _vendors;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadVendors() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _vendors = await _dbService.getAllVendors();
      print('Loaded ${_vendors.length} vendors from local database');

      // If no local vendors found, try to fetch from Firestore
      if (_vendors.isEmpty) {
        print('No local vendors found, fetching from Firestore...');
        try {
          await _firebaseService.fetchVendorsFromFirestore();
          _vendors = await _dbService.getAllVendors();
          print('After Firestore fetch, loaded ${_vendors.length} vendors from local database');
        } catch (e) {
          print('Failed to fetch vendors from Firestore: $e');
          // If Firestore fetch fails, continue with empty list
          // This allows the app to work offline
        }
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error loading vendors: $e');
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addVendor(Vendor vendor) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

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

      _vendors.add(newVendor);
      print('Vendor added to provider list. Total vendors: ${_vendors.length}');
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

  Future<bool> updateVendor(Vendor vendor) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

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

      final index = _vendors.indexWhere((v) => v.id == vendor.id);
      if (index >= 0) {
        _vendors[index] = updated;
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

  Future<bool> deleteVendor(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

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

      _vendors.removeWhere((v) => v.id == id);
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

  Future<void> syncVendors() async {
    try {
      print('Starting vendor sync...');
      await _firebaseService.fetchVendorsFromFirestore();
      await loadVendors();
      print('Vendor sync completed. Total vendors: ${_vendors.length}');
    } catch (e) {
      print('Error during vendor sync: $e');
      _error = e.toString();
      notifyListeners();
    }
  }

  Vendor? getVendorById(String id) {
    try {
      return _vendors.firstWhere((v) => v.id == id);
    } catch (e) {
      return null;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
