import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milkmanagment/providers/index.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          _buildSectionHeader(context, 'Appearance'),
          Consumer(
            builder: (context, ref, _) {
              final isDarkMode = ref.watch(themeProvider);
              return ListTile(
                leading: Icon(
                  isDarkMode ? Icons.dark_mode : Icons.light_mode,
                ),
                title: const Text('Dark Mode'),
                trailing: Switch(
                  value: isDarkMode,
                  onChanged: (value) {
                    ref.read(themeProvider.notifier).setDarkMode(value);
                  },
                ),
              );
            },
          ),
          const Divider(),
          _buildSectionHeader(context, 'Data & Sync'),
          Consumer(
            builder: (context, ref, _) {
              final syncState = ref.watch(syncProvider);
              return ListTile(
                leading: const Icon(Icons.cloud_sync),
                title: const Text('Sync Now'),
                subtitle: syncState.isSyncing ? const Text('Syncing...') : null,
                trailing: syncState.isSyncing
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      )
                    : const Icon(Icons.chevron_right),
                onTap: syncState.isSyncing
                    ? null
                    : () {
                        ref.read(syncProvider.notifier).syncAll();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Syncing data...')),
                        );
                      },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Clear Local Cache'),
            onTap: () {
              _showConfirmDialog(
                context,
                'Clear Local Cache',
                'This will delete all local data. Online data will remain intact.',
                () async {
                  Navigator.pop(context);
                  await _clearLocalCache(context);
                },
              );
            },
          ),
          const Divider(),
          _buildSectionHeader(context, 'Account'),
          Consumer(
            builder: (context, ref, _) {
              return ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () {
                  _showConfirmDialog(
                    context,
                    'Logout',
                    'Are you sure you want to logout?',
                    () {
                      ref.read(authProvider.notifier).logout();
                      Navigator.of(context).pushReplacementNamed('/login');
                    },
                  );
                },
              );
            },
          ),
          const Divider(),
          _buildSectionHeader(context, 'About'),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('App Version'),
            subtitle: const Text('1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('About'),
            subtitle: const Text('Milk Vendor Management System'),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Milk Management'),
                  content: const Text(
                    'A production-ready Flutter application for managing milk vendors and daily entries.\n\nFeatures:\n- Offline-first with SQLite\n- Automatic sync with Firestore\n- Multi-user support\n- Dark mode\n- Admin dashboard',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
      ),
    );
  }

  void _showConfirmDialog(
    BuildContext context,
    String title,
    String message,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: onConfirm,
            child: const Text('Confirm', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _clearLocalCache(BuildContext context) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Local cache clearing not implemented yet')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }
}
