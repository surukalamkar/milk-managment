import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:milkmanagment/models/index.dart';

class DatabaseService {
  static const String _databaseName = 'milk_management.db';
  static const int _databaseVersion = 1;

  static const String vendorTable = 'vendors';
  static const String milkEntryTable = 'milk_entries';
  static const String syncStatusTable = 'sync_status';
  static const String userTable = 'users';

  static final DatabaseService _instance = DatabaseService._internal();

  Database? _database;

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  Future<void> initialize() async {
    if (_database == null) {
      try {
        _database = await _initializeDatabase();
        print('Database initialized successfully');
      } catch (e) {
        print('Failed to initialize database: $e');
        throw Exception('Failed to initialize database: $e');
      }
    } else {
      print('Database already initialized');
    }
  }

  Future<Database> get database async {
    if (_database == null) {
      try {
        _database = await _initializeDatabase();
      } catch (e) {
        throw Exception('Failed to initialize database: $e');
      }
    }
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    final String path = join(await getDatabasesPath(), _databaseName);
    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $userTable (
        uid TEXT PRIMARY KEY,
        email TEXT NOT NULL,
        name TEXT NOT NULL,
        role TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $vendorTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        phone TEXT NOT NULL,
        email TEXT NOT NULL,
        address TEXT NOT NULL,
        accountNumber TEXT NOT NULL,
        bankName TEXT NOT NULL,
        cowRate REAL NOT NULL,
        buffaloRate REAL NOT NULL,
        goatRate REAL NOT NULL,
        totalLiters REAL NOT NULL,
        totalAmount REAL NOT NULL,
        isActive INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        lastModified TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $milkEntryTable (
        id TEXT PRIMARY KEY,
        vendorId TEXT NOT NULL,
        milkType TEXT NOT NULL,
        liters REAL NOT NULL,
        pricePerLiter REAL NOT NULL,
        totalAmount REAL NOT NULL,
        entryDate TEXT NOT NULL,
        session TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        lastModified TEXT NOT NULL,
        notes TEXT NOT NULL,
        FOREIGN KEY (vendorId) REFERENCES $vendorTable (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $syncStatusTable (
        id TEXT PRIMARY KEY,
        entityId TEXT NOT NULL,
        entityType TEXT NOT NULL,
        state TEXT NOT NULL,
        error TEXT,
        lastAttempt TEXT NOT NULL,
        retryCount INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_milk_entry_vendor ON $milkEntryTable (vendorId)
    ''');

    await db.execute('''
      CREATE INDEX idx_milk_entry_date ON $milkEntryTable (entryDate)
    ''');

    await db.execute('''
      CREATE INDEX idx_sync_status_entity ON $syncStatusTable (entityId, entityType)
    ''');
  }

  Future<void> insertUser(User user) async {
    final db = await database;
    await db.insert(
      userTable,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<User?> getUser(String uid) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      userTable,
      where: 'uid = ?',
      whereArgs: [uid],
    );
    return result.isNotEmpty ? User.fromMap(result.first) : null;
  }

  Future<void> insertVendor(Vendor vendor) async {
    final db = await database;
    final map = vendor.toMap();
    // Convert boolean values to integers for SQLite compatibility
    final sqliteMap = map.map((key, value) {
      if (value is bool) {
        return MapEntry(key, value ? 1 : 0);
      }
      return MapEntry(key, value);
    });
    await db.insert(
      vendorTable,
      sqliteMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Vendor>> getAllVendors() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      vendorTable,
      where: 'isActive = ?',
      whereArgs: [1],
      orderBy: 'name ASC',
    );
    print('Database query returned ${result.length} vendor records');
    final vendors = result.map((map) => Vendor.fromMap(map)).toList();
    print('Parsed ${vendors.length} vendors from database');
    return vendors;
  }

  Future<Vendor?> getVendor(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      vendorTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty ? Vendor.fromMap(result.first) : null;
  }

  Future<void> updateVendor(Vendor vendor) async {
    final db = await database;
    await db.update(
      vendorTable,
      vendor.toMap(),
      where: 'id = ?',
      whereArgs: [vendor.id],
    );
  }

  Future<void> deleteVendor(String id) async {
    final db = await database;
    await db.update(
      vendorTable,
      {'isActive': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> insertMilkEntry(MilkEntry entry) async {
    final db = await database;
    await db.insert(
      milkEntryTable,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MilkEntry>> getMilkEntriesByVendor(String vendorId) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      milkEntryTable,
      where: 'vendorId = ?',
      whereArgs: [vendorId],
      orderBy: 'entryDate DESC',
    );
    return result.map((map) => MilkEntry.fromMap(map)).toList();
  }

  Future<List<MilkEntry>> getMilkEntriesByDate(DateTime date) async {
    final db = await database;
    final String dateStr = date.toString().split(' ')[0];
    final List<Map<String, dynamic>> result = await db.query(
      milkEntryTable,
      where: 'DATE(entryDate) = ?',
      whereArgs: [dateStr],
      orderBy: 'entryDate DESC',
    );
    return result.map((map) => MilkEntry.fromMap(map)).toList();
  }

  Future<List<MilkEntry>> getMilkEntriesInDateRange(DateTime start, DateTime end) async {
    final db = await database;
    final String startStr = start.toString().split(' ')[0];
    final String endStr = end.toString().split(' ')[0];
    final List<Map<String, dynamic>> result = await db.query(
      milkEntryTable,
      where: 'DATE(entryDate) BETWEEN ? AND ?',
      whereArgs: [startStr, endStr],
      orderBy: 'entryDate DESC',
    );
    return result.map((map) => MilkEntry.fromMap(map)).toList();
  }

  Future<MilkEntry?> getMilkEntry(String id) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      milkEntryTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    return result.isNotEmpty ? MilkEntry.fromMap(result.first) : null;
  }

  Future<void> updateMilkEntry(MilkEntry entry) async {
    final db = await database;
    await db.update(
      milkEntryTable,
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
  }

  Future<void> deleteMilkEntry(String id) async {
    final db = await database;
    await db.delete(
      milkEntryTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> insertSyncStatus(SyncStatus status) async {
    final db = await database;
    await db.insert(
      syncStatusTable,
      status.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<SyncStatus?> getSyncStatus(String entityId, String entityType) async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      syncStatusTable,
      where: 'entityId = ? AND entityType = ?',
      whereArgs: [entityId, entityType],
    );
    return result.isNotEmpty ? SyncStatus.fromMap(result.first) : null;
  }

  Future<List<SyncStatus>> getPendingSyncStatus() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      syncStatusTable,
      where: 'state = ?',
      whereArgs: ['pending'],
      orderBy: 'createdAt ASC',
    );
    return result.map((map) => SyncStatus.fromMap(map)).toList();
  }

  Future<List<SyncStatus>> getFailedSyncStatus() async {
    final db = await database;
    final List<Map<String, dynamic>> result = await db.query(
      syncStatusTable,
      where: 'state = ?',
      whereArgs: ['failed'],
      orderBy: 'createdAt ASC',
    );
    return result.map((map) => SyncStatus.fromMap(map)).toList();
  }

  Future<void> updateSyncStatus(SyncStatus status) async {
    final db = await database;
    await db.update(
      syncStatusTable,
      status.toMap(),
      where: 'id = ?',
      whereArgs: [status.id],
    );
  }

  Future<void> clearDatabase() async {
    final db = await database;
    await db.delete(syncStatusTable);
    await db.delete(milkEntryTable);
    await db.delete(vendorTable);
    await db.delete(userTable);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
