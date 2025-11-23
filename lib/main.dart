import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:milkmanagment/config/theme.dart';
import 'package:milkmanagment/firebase_options.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/providers/index.dart';
import 'package:milkmanagment/services/index.dart';
import 'package:milkmanagment/screens/auth/forgot_password_screen.dart';
import 'package:milkmanagment/screens/auth/login_screen.dart';
import 'package:milkmanagment/screens/auth/register_screen.dart';
import 'package:milkmanagment/screens/home_screen.dart';
import 'package:milkmanagment/screens/milk_entries/add_milk_entry_screen.dart';
import 'package:milkmanagment/screens/milk_entries/edit_milk_entry_screen.dart';
import 'package:milkmanagment/screens/settings_screen.dart';
import 'package:milkmanagment/screens/vendors/add_vendor_screen.dart';
import 'package:milkmanagment/screens/vendors/edit_vendor_screen.dart';
import 'package:milkmanagment/screens/vendors/vendor_list_screen.dart';
import 'package:milkmanagment/screens/admin/admin_dashboard.dart';
import 'package:milkmanagment/screens/billing/billing_screen.dart';
import 'dart:developer';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database
  try {
    await DatabaseService().initialize();
  } catch (e) {
    log('Database initialization failed: $e');
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    // Firebase app already exists, continue
    log('Firebase already initialized: $e');
  }
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => VendorProvider()),
        ChangeNotifierProvider(create: (_) => MilkEntryProvider()),
        ChangeNotifierProvider(create: (_) => SyncProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Milk Management',
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: Consumer<AuthProvider>(
              builder: (context, authProvider, _) {
                if (authProvider.isLoggedIn) {
                  return const HomeScreen();
                }
                return const LoginScreen();
              },
            ),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/register': (context) {
                final email = ModalRoute.of(context)?.settings.arguments as String?;
                return RegisterScreen(initialEmail: email);
              },
              '/forgot-password': (context) => const ForgotPasswordScreen(),
              '/home': (context) => const HomeScreen(),
              '/vendors': (context) => const VendorListScreen(),
              '/add-vendor': (context) => const AddVendorScreen(),
              '/edit-vendor': (context) {
                final vendor = ModalRoute.of(context)?.settings.arguments as Vendor?;
                return vendor != null
                    ? EditVendorScreen(vendor: vendor)
                    : const VendorListScreen();
              },
              '/add-entry': (context) => const AddMilkEntryScreen(),
              '/edit-entry': (context) {
                final entry = ModalRoute.of(context)?.settings.arguments as MilkEntry?;
                return entry != null
                    ? EditMilkEntryScreen(entry: entry)
                    : const AddMilkEntryScreen();
              },
              '/admin': (context) => const AdminDashboard(),
              '/billing': (context) => const BillingScreen(),
              '/settings': (context) => const SettingsScreen(),
            },
          );
        },
      ),
    );
  }
}
