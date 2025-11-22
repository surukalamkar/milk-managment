# Milk Vendor Management System

A production-ready Flutter application for managing milk vendors and daily milk entries with offline-first capabilities using SQLite and automatic sync with Firebase Firestore.

## 🚀 Features

### Core Features
- ✅ **Vendor Management**: Add, edit, delete, and search vendors
- ✅ **Milk Entry Tracking**: Record daily milk entries (Cow, Buffalo, Goat)
- ✅ **Multi-Type Support**: Track different milk types with individual rates
- ✅ **Historical Rates**: Store price per liter with each entry
- ✅ **Offline-First**: SQLite database for offline access
- ✅ **Automatic Sync**: Seamless sync with Firestore when online
- ✅ **Conflict Resolution**: Last-modified-wins strategy

### Admin Features
- 📊 **Dashboard**: Date-range analytics and summaries
- 📈 **Reports**: Top vendors, milk type breakdown, revenue tracking
- 📥 **Export**: CSV export for vendors and entries
- 🔍 **Sync Logs**: View all sync operations and status
- 📱 **Real-time Monitoring**: See pending/failed sync counts

### User Features
- 🔐 **Authentication**: Firebase email/password auth with role support
- 🌓 **Dark Mode**: Beautiful light and dark themes
- 📍 **Search & Filter**: Find vendors and entries quickly
- 🔔 **Sync Status**: Real-time sync indicators for each entry
- ⚡ **Manual Sync**: "Sync Now" button for instant synchronization

## 📋 Requirements

- Flutter 3.0+
- Dart 3.0+
- Firebase project setup
- iOS 11.0+ (for iOS)
- Android 5.0+ (for Android)

## 🔧 Installation

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/milkmanagment.git
cd milkmanagment
```

### 2. Install Flutter Dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

#### a. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication (Email/Password)
4. Create a Firestore database (Production mode)
5. Add your app (iOS/Android/Web)

#### b. Update Firebase Options
Replace placeholder values in `lib/firebase_options.dart`:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_WEB_API_KEY',
  appId: 'YOUR_WEB_APP_ID',
  messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
  projectId: 'YOUR_PROJECT_ID',
  authDomain: 'YOUR_PROJECT_ID.firebaseapp.com',
  databaseURL: 'https://YOUR_PROJECT_ID.firebaseio.com',
  storageBucket: 'YOUR_PROJECT_ID.appspot.com',
);
```

#### c. Set Firestore Security Rules

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    match /vendors/{vendorId} {
      allow read, write: if request.auth != null;
    }
    match /milk_entries/{entryId} {
      allow read, write: if request.auth != null;
    }
    match /sync_logs/{logId} {
      allow write: if request.auth != null;
      allow read: if request.auth.uid == resource.data.userId;
    }
  }
}
```

### 4. Run the App

```bash
flutter run
```

## 📱 Usage Guide

### Getting Started

1. **Sign Up**: Create an account with email and password
2. **Add Vendor**: Go to "Vendors" → Add your first milk vendor
3. **Add Entry**: Click "Add Entry" from home screen
4. **Track Progress**: View real-time stats on home screen

### Vendor Management

```
Home → View Vendors → [List of vendors]
                    → Add Vendor (fill form)
                    → Edit Vendor (tap card)
                    → Delete Vendor (popup menu)
```

**Vendor Form Fields**:
- Name (required)
- Phone number (10+ digits)
- Email address
- Address
- Bank account number
- Bank name

### Milk Entry Tracking

```
Home → Add Entry → Select Vendor
                 → Select Milk Type (Cow/Buffalo/Goat)
                 → Enter Date
                 → Enter Liters
                 → Enter Price per Liter
                 → Auto-calculates Total Amount
```

**Quick Actions**:
- View today's entries on home screen
- Filter entries by vendor
- Filter entries by date range
- Export entries as CSV

### Admin Panel

Access via **Home → Admin Panel**

**Dashboard Tab**:
- Select date range for analysis
- View summary cards (liters, revenue, entries)
- See top 5 vendors by revenue
- Check milk type breakdown

**Vendors Tab**:
- View all vendors
- Export vendors list to CSV

**Entries Tab**:
- View all entries in selected range
- Export entries to CSV

**Logs Tab**:
- View sync operation history
- Check status (SYNCED, FAILED, PENDING)
- Identify sync issues

### Sync Management

**Automatic Sync**:
- Happens automatically when device comes online
- Watch sync indicator on home screen
- No user action needed

**Manual Sync**:
- Click "Sync Now" on home screen
- Or Settings → Sync Now
- Useful for forcing immediate sync

**Checking Sync Status**:
- Home screen: Sync indicator (top right)
- Settings: View pending/failed counts
- Admin Panel → Logs: See sync history

### Settings

```
Settings → Dark Mode: Toggle light/dark theme
        → Sync Now: Manual sync trigger
        → Clear Cache: Remove all local data
        → Logout: Sign out of account
        → About: App information
```

## 🏗️ Project Structure

```
lib/
├── config/           # App theme configuration
├── models/           # Data models
├── services/         # Business logic & DB
├── providers/        # State management
├── widgets/          # Reusable components
├── screens/          # App screens
└── main.dart         # App entry point
```

Detailed structure: See [ARCHITECTURE.md](ARCHITECTURE.md)

## 🔄 Sync Logic Explanation

### How Offline-First Works

1. **User Action**: Add/edit/delete vendor or entry
2. **Local Save**: Data stored in SQLite immediately
3. **Sync Pending**: Entry marked as "pending" in sync_status table
4. **When Online**: Automatically syncs to Firestore
5. **Conflict Resolution**: Uses `lastModified` timestamp
   - If both local and remote have changes, latest wins
   - User can manually resolve conflicts

### Sync Status States

- **SYNCED** ✅: Successfully saved to Firestore
- **PENDING** ⏳: Waiting to sync (no connection or not attempted)
- **FAILED** ❌: Sync failed (error shown, can retry)

### Retry Strategy

- Auto-retry: When device comes online
- Manual retry: "Sync Now" button
- Max retries: Tracked but user can always retry

### Example Sync Flow

```
User adds vendor "John Farm"
  ↓
Saved to SQLite immediately (offline available)
  ↓
SyncStatus created as 'pending'
  ↓
App detects internet → Auto-syncs
  ↓
Firestore receives data
  ↓
SyncStatus updated to 'synced'
  ↓
User sees ✅ indicator
```

## 📊 Data Models

### Vendor
- ID, name, phone, email, address
- Bank account details
- Running totals (liters, amount)
- Timestamps (created, updated, lastModified)
- Active/inactive status

### Milk Entry
- ID, vendor reference, milk type
- Quantity (liters), price per liter, total amount
- Entry date (when milk was delivered)
- Notes
- Timestamps (created, updated, lastModified)

### User
- UID (Firebase), email, name
- Role (Admin, Accountant, Farmer)
- Timestamps

### Sync Status
- Entity ID & type (vendor/entry)
- Current state, error message
- Retry count, last attempt
- Creation timestamp

## 🎨 UI/UX Features

### Material Design 3
- Modern components
- Responsive layouts
- Accessible by default

### Custom Widgets
- **CustomButton**: Filled/outlined variants
- **CustomTextField**: With validation
- **VendorCard**: Quick vendor info
- **MilkEntryCard**: Entry details
- **SyncIndicator**: Live sync status
- **SummaryCard**: Dashboard stats

### Themes
- Light theme (green primary)
- Dark theme (complementary colors)
- Smooth transitions
- Persistent preference

## 🔐 Security

### Authentication
- Firebase email/password
- Password reset via email
- Role-based access (future enhancement)

### Data Protection
- HTTPS all communication
- Firestore security rules
- Local data in SQLite (device storage)
- No sensitive data in logs

### Best Practices
- Input validation on all forms
- Error handling throughout
- No secrets in code
- Proper scope management

## 📈 Performance

### Optimizations
- SQLite for fast local queries
- Index on frequently used fields
- Lazy loading in admin panel
- Efficient state management
- Minimal widget rebuilds

### Scalability
- Supports thousands of vendors
- Handles large date ranges
- Efficient pagination ready
- Cloud Firestore auto-scaling

## 🐛 Troubleshooting

### Issue: App won't connect to Firebase
**Solution**:
- Check internet connection
- Verify Firebase credentials in `firebase_options.dart`
- Check Firestore security rules allow your user
- Ensure Firebase project is active

### Issue: Sync not working
**Solution**:
- Check online status (Settings shows connection)
- Trigger manual sync (Settings → Sync Now)
- Check Admin Panel → Logs for errors
- Verify Firestore has data

### Issue: Data not showing up
**Solution**:
- Refresh screen (pull-to-refresh)
- Check date filters/ranges
- Verify search terms
- Check vendor active status (deleted vendors hidden)

### Issue: App crashes on startup
**Solution**:
- Clear app cache
- Reinstall app
- Check Flutter version compatibility
- Review logs with `flutter logs`

## 📚 Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)**: Detailed technical documentation
- **[API Reference](ARCHITECTURE.md#api-reference)**: Service method documentation
- **[Database Schema](ARCHITECTURE.md#database-schema)**: SQLite & Firestore structure
- **[Sync Logic](ARCHITECTURE.md#sync-architecture)**: Offline-first sync explanation

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Development

### Project Setup
```bash
flutter pub get
flutter pub global activate flutterfire_cli
flutterfire configure
```

### Running Tests
```bash
flutter test
```

### Build for Production
```bash
# Android
flutter build apk

# iOS
flutter build ios

# Web
flutter build web
```

## 📞 Support

For issues or questions:
1. Check [ARCHITECTURE.md](ARCHITECTURE.md)
2. Review [Troubleshooting](#-troubleshooting) section
3. Open an issue on GitHub
4. Check Firebase documentation

## 🎯 Roadmap

- [ ] User roles enforcement (Admin/Accountant/Farmer)
- [ ] Push notifications
- [ ] Biometric authentication
- [ ] Advanced analytics
- [ ] Multi-language support
- [ ] WhatsApp integration
- [ ] Invoice generation
- [ ] Photo quality verification
- [ ] Batch operations
- [ ] Offline payment tracking

## 🙏 Acknowledgments

- Flutter team for excellent framework
- Firebase for scalable backend
- Material Design for UI guidelines
- Provider package maintainers
- Open-source community

---

**Made with ❤️ for milk vendors**

Last Updated: 2025
