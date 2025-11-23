import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
    log('Firebase already initialized: $e');
  }
  runApp(const ProviderScope(child: MainApp()));
}
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: authState.isLoggedIn ? '/home' : '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) {
          final email = state.uri.queryParameters['email'];
          return RegisterScreen(initialEmail: email);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/vendors',
        builder: (context, state) => const VendorListScreen(),
      ),
      GoRoute(
        path: '/add-vendor',
        builder: (context, state) => const AddVendorScreen(),
      ),
      GoRoute(
        path: '/edit-vendor',
        builder: (context, state) {
          final vendor = state.extra as Vendor?;
          return vendor != null
              ? EditVendorScreen(vendor: vendor)
              : const VendorListScreen();
        },
      ),
      GoRoute(
        path: '/vendor-details',
        builder: (context, state) {
          return const VendorListScreen();
        },
      ),
      GoRoute(
        path: '/add-entry',
        builder: (context, state) => const AddMilkEntryScreen(),
      ),
      GoRoute(
        path: '/edit-entry',
        builder: (context, state) {
          final entry = state.extra as MilkEntry?;
          return entry != null
              ? EditMilkEntryScreen(entry: entry)
              : const AddMilkEntryScreen();
        },
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboard(),
      ),
      GoRoute(
        path: '/billing',
        builder: (context, state) => const BillingScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
    redirect: (context, state) {
      final isLoggedIn = authState.isLoggedIn;
      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToRegister = state.matchedLocation == '/register';
      final isGoingToForgotPassword = state.matchedLocation == '/forgot-password';
      if (!isLoggedIn && !isGoingToLogin && !isGoingToRegister && !isGoingToForgotPassword) {
        return '/login';
      }
      if (isLoggedIn && (isGoingToLogin || isGoingToRegister || isGoingToForgotPassword)) {
        return '/home';
      }
      return null;
    },
  );
});
class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeState = ref.watch(themeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Milk Management',
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: themeState ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
