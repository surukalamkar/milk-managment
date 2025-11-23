import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'package:milkmanagment/models/index.dart';
import 'database_service.dart';
import 'package:uuid/uuid.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  final DatabaseService _dbService = DatabaseService();

  static const String vendorsCollection = 'vendors';
  static const String milkEntriesCollection = 'milk_entries';
  static const String usersCollection = 'users';
  static const String syncLogsCollection = 'sync_logs';

  Future<void> uploadVendor(Vendor vendor) async {
    try {
      await _firestore
          .collection(vendorsCollection)
          .doc(vendor.name)
          .set(vendor.toMap(), SetOptions(merge: true));

      await _updateSyncStatus(vendor.id, 'vendor', SyncState.synced);
    } catch (e) {
      await _updateSyncStatus(vendor.id, 'vendor', SyncState.failed, error: e.toString());
      rethrow;
    }
  }

  Future<void> uploadMilkEntry(MilkEntry entry) async {
    try {
      await _firestore
          .collection(milkEntriesCollection)
          .doc(entry.id)
          .set(entry.toMap(), SetOptions(merge: true));

      await _updateSyncStatus(entry.id, 'milk_entry', SyncState.synced);
    } catch (e) {
      await _updateSyncStatus(entry.id, 'milk_entry', SyncState.failed, error: e.toString());
      rethrow;
    }
  }

  Future<void> uploadUser(User user) async {
    try {
      await _firestore
          .collection(usersCollection)
          .doc(user.uid)
          .set(user.toMap(), SetOptions(merge: true));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteVendorFromFirestore(String vendorName) async {
    try {
      await _firestore.collection(vendorsCollection).doc(vendorName).delete();
      await _updateSyncStatus(vendorName, 'vendor', SyncState.synced);
    } catch (e) {
      await _updateSyncStatus(vendorName, 'vendor', SyncState.failed, error: e.toString());
      rethrow;
    }
  }

  Future<void> deleteMilkEntryFromFirestore(String entryId) async {
    try {
      await _firestore.collection(milkEntriesCollection).doc(entryId).delete();
      await _updateSyncStatus(entryId, 'milk_entry', SyncState.synced);
    } catch (e) {
      await _updateSyncStatus(entryId, 'milk_entry', SyncState.failed, error: e.toString());
      rethrow;
    }
  }

  Future<List<Vendor>> fetchVendorsFromFirestore() async {
    try {
      final snapshot = await _firestore
          .collection(vendorsCollection)
          .get();

      final vendors = snapshot.docs.map((doc) {
        final data = doc.data();
        // Set id to document ID (which is vendor name) for consistency
        data['id'] = doc.id;
        final vendor = Vendor.fromMap(data);
        // Only return active vendors
        return vendor.isActive ? vendor : null;
      }).where((vendor) => vendor != null).cast<Vendor>().toList();

      for (var vendor in vendors) {
        await _dbService.insertVendor(vendor);
      }

      return vendors;
    } catch (e) {
      print('Error fetching vendors from Firestore: $e');
      rethrow;
    }
  }

  Future<List<MilkEntry>> fetchMilkEntriesFromFirestore({DateTime? startDate, DateTime? endDate}) async {
    try {
      Query query = _firestore.collection(milkEntriesCollection);

      if (startDate != null && endDate != null) {
        query = query
            .where('entryDate', isGreaterThanOrEqualTo: startDate.toIso8601String())
            .where('entryDate', isLessThanOrEqualTo: endDate.toIso8601String());
      }

      final snapshot = await query.get();
      final entries = snapshot.docs.map((doc) => MilkEntry.fromMap(doc.data() as Map<String, dynamic>)).toList();

      for (var entry in entries) {
        await _dbService.insertMilkEntry(entry);
      }

      return entries;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> syncAllPendingData() async {
    try {
      final pendingSync = await _dbService.getPendingSyncStatus();

      for (var syncStatus in pendingSync) {
        try {
          if (syncStatus.entityType == 'vendor') {
            final vendor = await _dbService.getVendor(syncStatus.entityId);
            if (vendor != null) {
              await uploadVendor(vendor);
            }
          } else if (syncStatus.entityType == 'milk_entry') {
            final entry = await _dbService.getMilkEntry(syncStatus.entityId);
            if (entry != null) {
              await uploadMilkEntry(entry);
            }
          }
        } catch (e) {
          final updated = syncStatus.copyWith(
            state: SyncState.failed,
            error: e.toString(),
            retryCount: syncStatus.retryCount + 1,
            lastAttempt: DateTime.now(),
          );
          await _dbService.updateSyncStatus(updated);

          await _logSync(
            syncStatus.entityId,
            syncStatus.entityType,
            'FAILED',
            e.toString(),
          );
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _updateSyncStatus(
    String entityId,
    String entityType,
    SyncState state, {
    String? error,
  }) async {
    final existing = await _dbService.getSyncStatus(entityId, entityType);

    final syncStatus = SyncStatus(
      id: existing?.id ?? const Uuid().v4(),
      entityId: entityId,
      entityType: entityType,
      state: state,
      error: error,
      lastAttempt: DateTime.now(),
      retryCount: (existing?.retryCount ?? 0) + (state == SyncState.failed ? 1 : 0),
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    await _dbService.insertSyncStatus(syncStatus);

    await _logSync(
      entityId,
      entityType,
      state.name.toUpperCase(),
      error,
    );
  }

  Future<void> _logSync(
    String entityId,
    String entityType,
    String status,
    String? error,
  ) async {
    try {
      final currentUser = _firebaseAuth.currentUser;
      if (currentUser == null) return;

      await _firestore.collection(syncLogsCollection).add({
        'userId': currentUser.uid,
        'entityId': entityId,
        'entityType': entityType,
        'status': status,
        'error': error,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } catch (e) {
    }
  }

  Future<void> uploadUserProfile(User user) async {
    try {
      await _dbService.insertUser(user);
      await uploadUser(user);
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> fetchUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection(usersCollection).doc(uid).get();
      if (doc.exists) {
        final user = User.fromMap(doc.data()!);
        await _dbService.insertUser(user);
        return user;
      }
      return null;
    } catch (e) {
      final localUser = await _dbService.getUser(uid);
      return localUser;
    }
  }

  Future<void> resolveConflict(String entityId, String entityType) async {
    final existing = await _dbService.getSyncStatus(entityId, entityType);
    if (existing != null) {
      final updated = existing.copyWith(
        state: SyncState.pending,
        error: null,
        lastAttempt: DateTime.now(),
      );
      await _dbService.updateSyncStatus(updated);
    }
  }

  Future<List<Map<String, dynamic>>> getSyncLogs(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(syncLogsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(100)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      return [];
    }
  }
}
