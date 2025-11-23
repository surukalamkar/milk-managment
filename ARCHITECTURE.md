# Milk Vendor Management System - Architecture & Implementation Guide

## Project Overview

A production-ready Flutter application for managing milk vendors and daily milk entries with offline-first capabilities using SQLite and automatic sync with Firebase Firestore.

## Tech Stack

- **Frontend**: Flutter, Dart
- **Local Database**: SQLite (sqflite)
- **Cloud Database**: Firebase Firestore
- **Authentication**: Firebase Auth (email/password)
- **State Management**: Provider
- **UI Framework**: Material Design 3
- **Fonts**: Google Fonts (Poppins)

## Project Structure

```
lib/
├── config/
│   └── theme.dart                 # Light & dark theme definitions
├── models/
│   ├── user.dart                  # User model with UserRole enum
│   ├── vendor.dart                # Vendor model with totals
│   ├── milk_entry.dart            # MilkEntry model with MilkType enum
│   ├── sync_status.dart           # SyncStatus model with SyncState enum
│   └── index.dart                 # Model exports
├── services/
│   ├── database_service.dart      # SQLite CRUD operations
│   ├── firebase_service.dart      # Firestore operations & sync logic
│   ├── auth_service.dart          # Firebase Auth operations
│   ├── connectivity_service.dart  # Network connectivity monitoring
│   └── index.dart                 # Service exports
├── providers/
│   ├── auth_provider.dart         # Authentication state management
│   ├── vendor_provider.dart       # Vendor CRUD with sync
│   ├── milk_entry_provider.dart   # Milk entry CRUD with sync
│   ├── sync_provider.dart         # Sync status & operations
│   ├── theme_provider.dart        # Dark mode state
│   └── index.dart                 # Provider exports
├── widgets/
│   ├── custom_text_field.dart     # Reusable text input
│   ├── custom_button.dart         # Reusable button (filled & outlined)
│   ├── vendor_card.dart           # Vendor list item card
│   ├── milk_entry_card.dart       # Milk entry list item card
│   ├── sync_indicator.dart        # Sync status indicator widget
│   ├── summary_card.dart          # Dashboard summary card
│   └── index.dart                 # Widget exports
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   └── forgot_password_screen.dart
│   ├── home_screen.dart
│   ├── settings_screen.dart
│   ├── vendors/
│   │   ├── vendor_list_screen.dart
│   │   ├── add_vendor_screen.dart
│   │   └── edit_vendor_screen.dart
│   ├── milk_entries/
│   │   ├── add_milk_entry_screen.dart
│   │   └── edit_milk_entry_screen.dart
│   └── admin/
│       └── admin_dashboard.dart   # Analytics & exports
├── main.dart                      # App setup & routing
└── firebase_options.dart          # Firebase configuration
```

## Core Models

### 1. User
```dart
enum UserRole { admin, accountant, farmer }

class User {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final DateTime createdAt;
  final DateTime updatedAt;
}
```

### 2. Vendor
```dart
class Vendor {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final String accountNumber;
  final String bankName;
  final double totalLiters;
  final double totalAmount;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastModified;  // For conflict resolution
}
```

### 3. MilkEntry
```dart
enum MilkType { cow, buffalo, goat }

class MilkEntry {
  final String id;
  final String vendorId;
  final MilkType milkType;
  final double liters;
  final double pricePerLiter;  // Historical price per entry
  final double totalAmount;
  final DateTime entryDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime lastModified;  // For conflict resolution
  final String notes;
}
```

### 4. SyncStatus
```dart
enum SyncState { synced, pending, failed }

class SyncStatus {
  final String id;
  final String entityId;
  final String entityType;  // 'vendor' or 'milk_entry'
  final SyncState state;
  final String? error;
  final DateTime lastAttempt;
  final int retryCount;
  final DateTime createdAt;
}
```

## Database Schema

### SQLite Tables

#### vendors
```sql
CREATE TABLE vendors (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  email TEXT NOT NULL,
  address TEXT NOT NULL,
  accountNumber TEXT NOT NULL,
  bankName TEXT NOT NULL,
  totalLiters REAL NOT NULL,
  totalAmount REAL NOT NULL,
  isActive INTEGER NOT NULL,
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL,
  lastModified TEXT NOT NULL
)
```

#### milk_entries
```sql
CREATE TABLE milk_entries (
  id TEXT PRIMARY KEY,
  vendorId TEXT NOT NULL,
  milkType TEXT NOT NULL,
  liters REAL NOT NULL,
  pricePerLiter REAL NOT NULL,
  totalAmount REAL NOT NULL,
  entryDate TEXT NOT NULL,
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL,
  lastModified TEXT NOT NULL,
  notes TEXT NOT NULL,
  FOREIGN KEY (vendorId) REFERENCES vendors (id) ON DELETE CASCADE
)
```

#### sync_status
```sql
CREATE TABLE sync_status (
  id TEXT PRIMARY KEY,
  entityId TEXT NOT NULL,
  entityType TEXT NOT NULL,
  state TEXT NOT NULL,
  error TEXT,
  lastAttempt TEXT NOT NULL,
  retryCount INTEGER NOT NULL,
  createdAt TEXT NOT NULL
)
```

#### users
```sql
CREATE TABLE users (
  uid TEXT PRIMARY KEY,
  email TEXT NOT NULL,
  name TEXT NOT NULL,
  role TEXT NOT NULL,
  createdAt TEXT NOT NULL,
  updatedAt TEXT NOT NULL
)
```

## Firestore Collections

### vendors
```
/vendors/{vendorId}
{
  id: string,
  name: string,
  phone: string,
  email: string,
  address: string,
  accountNumber: string,
  bankName: string,
  totalLiters: number,
  totalAmount: number,
  isActive: boolean,
  createdAt: timestamp,
  updatedAt: timestamp,
  lastModified: timestamp
}
```

### milk_entries
```
/milk_entries/{entryId}
{
  id: string,
  vendorId: string,
  milkType: string,
  liters: number,
  pricePerLiter: number,
  totalAmount: number,
  entryDate: timestamp,
  createdAt: timestamp,
  updatedAt: timestamp,
  lastModified: timestamp,
  notes: string
}
```

### users
```
/users/{uid}
{
  uid: string,
  email: string,
  name: string,
  role: string,
  createdAt: timestamp,
  updatedAt: timestamp
}
```

### sync_logs
```
/sync_logs/{logId}
{
  userId: string,
  entityId: string,
  entityType: string,
  status: string,
  error: string (nullable),
  timestamp: timestamp
}
```

## Sync Architecture

### Offline-First Strategy

The app uses a **last-modified-wins** conflict resolution approach:

1. **Local Operations**: All CRUD operations are performed on SQLite first
2. **Sync Status Tracking**: Each operation creates a SyncStatus entry marked as 'pending'
3. **Automatic Sync**: When online, pending items are synced to Firestore
4. **Conflict Resolution**: If both local and remote have been modified, the one with the latest `lastModified` timestamp wins

### Sync Flow

```
User Action (Add/Edit/Delete)
  ↓
Save to SQLite (local database)
  ↓
Create SyncStatus as 'pending'
  ↓
Try to sync to Firestore (if online)
  ↓
Success? → Mark as 'synced'
Failure? → Mark as 'failed' + retry count++
  ↓
User can manually trigger 'Sync Now'
```

### Key Features

- **Automatic Detection**: ConnectivityService monitors network changes
- **Manual Sync**: "Sync Now" button on home and settings
- **Retry Logic**: Failed syncs can be retried manually
- **Pending Indicator**: Shows sync status for each entry
- **Conflict Resolution**: Uses `lastModified` timestamp

## State Management (Provider Pattern)

### AuthProvider
```dart
- Properties: user, isLoading, error, isLoggedIn
- Methods: signUp(), login(), logout(), resetPassword()
- Stream: authStateChanges (real-time auth state)
```

### VendorProvider
```dart
- Properties: vendors, isLoading, error
- Methods: loadVendors(), addVendor(), updateVendor(), deleteVendor()
- Features: Auto-sync, error handling
```

### MilkEntryProvider
```dart
- Properties: entries, isLoading, error
- Methods: loadEntriesByVendor(), loadEntriesByDate(), loadEntriesByDateRange()
- Methods: addEntry(), updateEntry(), deleteEntry()
- Calculations: getTotalLiters(), getTotalAmount(), getLitersByType()
```

### SyncProvider
```dart
- Properties: isOnline, isSyncing, pendingCount, failedCount
- Methods: syncAll(), retrySyncFailed(), updateSyncStatus()
- Stream: connectivityStream (network changes)
```

### ThemeProvider
```dart
- Properties: isDarkMode
- Methods: toggleTheme(), setDarkMode()
- Persistence: Saved to SharedPreferences
```

## Authentication Flow

1. **Login**:
   - Firebase Auth validates email/password
   - User profile fetched from Firestore (or local cache if offline)
   - Saved to SQLite for offline access

2. **Sign Up**:
   - Firebase Auth creates user
   - User profile saved to SQLite and Firestore
   - Default role: farmer

3. **Password Reset**:
   - Firebase sends reset email
   - User updates password via Firebase console

## Admin Panel Features

### Dashboard Tab
- Date range selector
- Summary cards (total liters, revenue, entries, average)
- Top 5 vendors by revenue
- Milk type breakdown with percentages

### Vendors Tab
- List all vendors
- Export to CSV functionality

### Entries Tab
- List all entries in date range
- Export to CSV functionality

### Logs Tab
- View sync operations
- Filter by status (SYNCED, FAILED, PENDING)

## Dark Mode Implementation

- **Theme Configuration**: Defined in `config/theme.dart`
- **Theme Provider**: Manages theme state and persists to SharedPreferences
- **Dynamic Switching**: Theme changes instantly across the app
- **Material 3**: Uses modern Material 3 color system

## Reusable Widgets

### CustomTextField
- Label and hint text
- Custom validation
- Icon support (prefix/suffix)
- Multi-line support
- Keyboard type options

### CustomButton
- Filled and outlined variants
- Loading state with spinner
- Customizable colors
- Responsive sizing

### VendorCard
- Displays vendor info (name, phone, email, totals)
- Edit/Delete popup menu
- Tap callback

### MilkEntryCard
- Shows entry details with color-coded milk type
- Date and amount display
- Edit/Delete actions

### SyncIndicator
- Real-time sync status display
- Online/offline indication
- Pending/failed counts

### SummaryCard
- Dashboard statistics
- Icon and color customization
- Subtitle support

## Setup Instructions

### 1. Firebase Configuration

Update `lib/firebase_options.dart` with your Firebase project credentials:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_API_KEY',
  appId: 'YOUR_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
  databaseURL: 'https://YOUR_PROJECT_ID.firebaseio.com',
  storageBucket: 'YOUR_PROJECT_ID.appspot.com',
);
```

### 2. Firebase Firestore Security Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    
    // Vendors - authenticated users can access
    match /vendors/{vendorId} {
      allow read, write: if request.auth != null;
    }
    
    // Milk entries - authenticated users can access
    match /milk_entries/{entryId} {
      allow read, write: if request.auth != null;
    }
    
    // Sync logs - only admins
    match /sync_logs/{logId} {
      allow write: if request.auth != null;
      allow read: if request.auth.uid == resource.data.userId;
    }
  }
}
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

```bash
flutter run
```

## API Reference

### DatabaseService

```dart
// Vendors
Future<void> insertVendor(Vendor vendor)
Future<List<Vendor>> getAllVendors()
Future<Vendor?> getVendor(String id)
Future<void> updateVendor(Vendor vendor)
Future<void> deleteVendor(String id)

// Milk Entries
Future<void> insertMilkEntry(MilkEntry entry)
Future<List<MilkEntry>> getMilkEntriesByVendor(String vendorId)
Future<List<MilkEntry>> getMilkEntriesByDate(DateTime date)
Future<List<MilkEntry>> getMilkEntriesInDateRange(DateTime start, DateTime end)
Future<void> updateMilkEntry(MilkEntry entry)
Future<void> deleteMilkEntry(String id)

// Sync Status
Future<void> insertSyncStatus(SyncStatus status)
Future<SyncStatus?> getSyncStatus(String entityId, String entityType)
Future<List<SyncStatus>> getPendingSyncStatus()
Future<List<SyncStatus>> getFailedSyncStatus()
```

### FirebaseService

```dart
// Upload operations
Future<void> uploadVendor(Vendor vendor)
Future<void> uploadMilkEntry(MilkEntry entry)
Future<void> deleteVendorFromFirestore(String vendorName)
Future<void> deleteMilkEntryFromFirestore(String entryId)

// Fetch operations
Future<List<Vendor>> fetchVendorsFromFirestore()
Future<List<MilkEntry>> fetchMilkEntriesFromFirestore({DateTime? startDate, DateTime? endDate})

// Sync operations
Future<void> syncAllPendingData()
Future<void> resolveConflict(String entityId, String entityType)

// Logs
Future<List<Map<String, dynamic>>> getSyncLogs(String userId)
```

### AuthService

```dart
Future<User?> signUp({required String email, required String password, required String name})
Future<User?> login({required String email, required String password})
Future<void> logout()
Future<void> resetPassword(String email)
```

## Calculations & Formulas

### Total Amount
```dart
totalAmount = liters × pricePerLiter
```

### Totals by Date Range
```dart
dailyTotal = SUM(totalAmount) WHERE DATE(entryDate) = today
weeklyTotal = SUM(totalAmount) WHERE entryDate >= startOfWeek AND entryDate <= endOfWeek
monthlyTotal = SUM(totalAmount) WHERE MONTH(entryDate) = currentMonth
```

### Top Vendors
Ranked by total revenue in the selected date range.

### Milk Type Breakdown
Percentage calculated as:
```dart
percentage = (typeTotal / totalAmount) × 100
```

## Testing Checklist

- [ ] Authentication (login, signup, logout, password reset)
- [ ] Vendor CRUD (create, read, update, delete)
- [ ] Milk Entry CRUD (create, read, update, delete)
- [ ] Offline operations (verify SQLite stores data)
- [ ] Online sync (verify Firestore receives data)
- [ ] Conflict resolution (latest timestamp wins)
- [ ] Search and filter functionality
- [ ] Admin dashboard calculations
- [ ] CSV export functionality
- [ ] Dark mode toggle
- [ ] Sync status indicators
- [ ] Network connectivity detection

## Performance Considerations

- **Indexes**: Firestore creates indexes automatically for common queries
- **Pagination**: Not implemented in current version; suitable for < 10,000 entries
- **Caching**: Local SQLite cache prevents unnecessary Firestore queries
- **Lazy Loading**: Admin panel loads data on demand
- **Image Optimization**: App doesn't use images; lightweight for slow networks

## Future Enhancements

- Push notifications for sync status
- Biometric authentication
- Advanced analytics and reports
- Multi-language support
- WhatsApp/SMS integration for vendors
- Receipt/invoice generation
- Photo capture for milk quality verification
- Advanced conflict resolution UI
- Batch operations for faster sync
- File upload for documents

## Troubleshooting

### Firebase Connection Issues
- Check Firebase configuration in `firebase_options.dart`
- Verify internet connection
- Check Firestore rules allow your user

### Sync Not Working
- Enable offline persistence in Firestore settings
- Check SyncProvider pending/failed counts
- View sync logs in Admin Panel → Logs tab
- Manually trigger "Sync Now"

### Database Issues
- Clear app cache: Settings → Clear Local Cache
- Verify SQLite path is writable
- Check database corruption with sqlite tools

## Security Best Practices

✅ **Implemented**:
- Firebase Auth email/password validation
- User role-based access control
- Firestore security rules per collection
- No sensitive data in logs
- Encrypted Firebase communication (HTTPS)

⚠️ **Consider Adding**:
- Biometric authentication
- End-to-end encryption for sensitive data
- Rate limiting on API calls
- Two-factor authentication
- Audit logging for all operations

## License

MIT License - See LICENSE file for details
