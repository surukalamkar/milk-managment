import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:milkmanagment/providers/sync_provider.dart';

class SyncIndicator extends StatelessWidget {
  const SyncIndicator({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<SyncProvider>(
      builder: (context, syncProvider, child) {
        if (syncProvider.isOnline && syncProvider.isSyncing) {
          return Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(
                    Theme.of(context).primaryColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Text('Syncing...'),
            ],
          );
        }

        if (!syncProvider.isOnline) {
          return Row(
            children: [
              const Icon(Icons.cloud_off, size: 16, color: Colors.orange),
              const SizedBox(width: 8),
              const Text('Offline'),
            ],
          );
        }

        if (syncProvider.pendingCount > 0) {
          return Row(
            children: [
              const Icon(Icons.cloud_upload, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              Text('${syncProvider.pendingCount} pending'),
            ],
          );
        }

        if (syncProvider.failedCount > 0) {
          return Row(
            children: [
              const Icon(Icons.error_outline, size: 16, color: Colors.red),
              const SizedBox(width: 8),
              Text('${syncProvider.failedCount} failed'),
            ],
          );
        }

        return Row(
          children: [
            const Icon(Icons.cloud_done, size: 16, color: Colors.green),
            const SizedBox(width: 8),
            const Text('Synced'),
          ],
        );
      },
    );
  }
}
