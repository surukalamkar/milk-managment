import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:milkmanagment/providers/index.dart';
import 'package:milkmanagment/widgets/index.dart';
import 'package:intl/intl.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Initialize data loading
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vendorProvider.notifier).syncVendors();
      ref.read(milkEntryProvider.notifier).loadEntriesByDate(DateTime.now());
      ref.read(syncProvider.notifier).updateSyncStatus();
    });
    return Scaffold(
      appBar: AppBar(
        title: const Text('Milk Management'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              context.push('/settings');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(syncProvider.notifier).syncAll();
          await ref.read(vendorProvider.notifier).loadVendors();
          await ref.read(milkEntryProvider.notifier).loadEntriesByDate(DateTime.now());
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome!',
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          ref.watch(authProvider).user?.name ?? 'User',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: SyncIndicator(),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(
                      DateFormat('EEEE, d MMMM').format(DateTime.now()),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSummaryCards(context, ref),
                const SizedBox(height: 24),
                _buildActionButtons(context, ref),
                const SizedBox(height: 24),
                _buildTodayEntries(context, ref),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards(BuildContext context, WidgetRef ref) {
    final milkEntryState = ref.watch(milkEntryProvider);
    final totalLiters = ref.read(milkEntryProvider.notifier).getTotalLiters();
    final totalAmount = ref.read(milkEntryProvider.notifier).getTotalAmount();

    return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            SummaryCard(
              title: "Today's Liters",
              value: totalLiters.toStringAsFixed(2),
              subtitle: 'litres',
              backgroundColor: Colors.blue.withOpacity(0.1),
              textColor: Colors.blue,
              icon: Icons.local_drink,
            ),
            SummaryCard(
              title: "Today's Amount",
              value: '₹${totalAmount.toStringAsFixed(2)}',
              subtitle: 'rupees',
              backgroundColor: Colors.green.withOpacity(0.1),
              textColor: Colors.green,
              icon: Icons.currency_rupee,
            ),
            SummaryCard(
              title: 'Total Vendors',
              value: ref.watch(vendorProvider).vendors.length.toString(),
              subtitle: 'active',
              backgroundColor: Colors.orange.withOpacity(0.1),
              textColor: Colors.orange,
              icon: Icons.people,
            ),
            SummaryCard(
              title: 'Entries Today',
              value: milkEntryState.entries.length.toString(),
              subtitle: 'entries',
              backgroundColor: Colors.purple.withOpacity(0.1),
              textColor: Colors.purple,
              icon: Icons.receipt,
            ),
          ],
        );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                label: 'Add Entry',
                onPressed: () {
                  context.push('/add-entry');
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                label: 'View Vendors',
                onPressed: () {
                  context.push('/vendors');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                label: 'Billing',
                isOutlined: true,
                onPressed: () {
                  context.push('/billing');
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                label: 'Admin Panel',
                isOutlined: true,
                onPressed: () {
                  context.push('/admin');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: CustomButton(
                label: 'Sync Now',
                isOutlined: true,
                onPressed: () {
                  ref.read(syncProvider.notifier).syncAll();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Syncing data...')),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodayEntries(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Entries",
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Builder(
          builder: (context) {
            final milkEntryState = ref.watch(milkEntryProvider);
            if (milkEntryState.entries.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.inbox_outlined,
                        size: 48,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No entries for today',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: milkEntryState.entries.length,
              itemBuilder: (context, index) {
                final entry = milkEntryState.entries[index];
                final vendor = ref.read(vendorProvider).getVendorById(entry.vendorId);

                return MilkEntryCard(
                  entry: entry,
                  vendorName: vendor?.name ?? 'Unknown',
                  onEdit: () {
                    context.push('/edit-entry', extra: entry);
                  },
                  onDelete: () {
                    _showDeleteDialog(
                      context,
                      'Delete Entry',
                      'Are you sure you want to delete this entry?',
                      () {
                        ref.read(milkEntryProvider.notifier).deleteEntry(entry.id);
                        Navigator.pop(context);
                      },
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _showDeleteDialog(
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
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
