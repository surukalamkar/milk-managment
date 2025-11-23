import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milkmanagment/providers/sync_provider.dart';

class SyncIndicator extends ConsumerWidget {
  const SyncIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final syncData = ref.watch(syncProvider);

    if (syncData.isOnline && syncData.isSyncing) {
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

    if (!syncData.isOnline) {
      return Row(
        children: [
          const Icon(Icons.cloud_off, size: 16, color: Colors.orange),
          const SizedBox(width: 8),
          const Text('Offline'),
        ],
      );
    }

    if (syncData.pendingCount > 0) {
      return Row(
        children: [
          const Icon(Icons.cloud_upload, size: 16, color: Colors.blue),
          const SizedBox(width: 8),
          Text('${syncData.pendingCount} pending'),
        ],
      );
    }

    if (syncData.failedCount > 0) {
      return Row(
        children: [
          const Icon(Icons.error_outline, size: 16, color: Colors.red),
          const SizedBox(width: 8),
          Text('${syncData.failedCount} failed'),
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
  }
}
