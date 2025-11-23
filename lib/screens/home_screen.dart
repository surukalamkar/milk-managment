import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:milkmanagment/providers/index.dart';
import 'package:milkmanagment/widgets/index.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vendorProvider = context.read<VendorProvider>();
      final milkEntryProvider = context.read<MilkEntryProvider>();
      final syncProvider = context.read<SyncProvider>();

      // Always sync vendors from Firebase to ensure latest data
      vendorProvider.syncVendors();
      milkEntryProvider.loadEntriesByDate(DateTime.now());
      syncProvider.updateSyncStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Milk Management'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).pushNamed('/settings');
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final syncProvider = context.read<SyncProvider>();
          await syncProvider.syncAll();
          final vendorProvider = context.read<VendorProvider>();
          final milkEntryProvider = context.read<MilkEntryProvider>();
          await vendorProvider.loadVendors();
          await milkEntryProvider.loadEntriesByDate(DateTime.now());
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
                        Consumer<AuthProvider>(
                          builder: (context, authProvider, _) {
                            return Text(
                              authProvider.user?.name ?? 'User',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                            );
                          },
                        ),
                      ],
                    ),
                    Consumer<SyncProvider>(
                      builder: (context, syncProvider, _) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: SyncIndicator(),
                        );
                      },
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
                _buildSummaryCards(),
                const SizedBox(height: 24),
                _buildActionButtons(),
                const SizedBox(height: 24),
                _buildTodayEntries(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Consumer<MilkEntryProvider>(
      builder: (context, milkEntryProvider, _) {
        final totalLiters = milkEntryProvider.getTotalLiters();
        final totalAmount = milkEntryProvider.getTotalAmount();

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
            Consumer<VendorProvider>(
              builder: (context, vendorProvider, _) {
                return SummaryCard(
                  title: 'Total Vendors',
                  value: vendorProvider.vendors.length.toString(),
                  subtitle: 'active',
                  backgroundColor: Colors.orange.withOpacity(0.1),
                  textColor: Colors.orange,
                  icon: Icons.people,
                );
              },
            ),
            SummaryCard(
              title: 'Entries Today',
              value: milkEntryProvider.entries.length.toString(),
              subtitle: 'entries',
              backgroundColor: Colors.purple.withOpacity(0.1),
              textColor: Colors.purple,
              icon: Icons.receipt,
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                label: 'Add Entry',
                onPressed: () {
                  Navigator.of(context).pushNamed('/add-entry');
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                label: 'View Vendors',
                onPressed: () {
                  Navigator.of(context).pushNamed('/vendors');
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
                  Navigator.of(context).pushNamed('/billing');
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: CustomButton(
                label: 'Admin Panel',
                isOutlined: true,
                onPressed: () {
                  Navigator.of(context).pushNamed('/admin');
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
                  context.read<SyncProvider>().syncAll();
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

  Widget _buildTodayEntries() {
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
        Consumer2<MilkEntryProvider, VendorProvider>(
          builder: (context, milkEntryProvider, vendorProvider, _) {
            if (milkEntryProvider.entries.isEmpty) {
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
              itemCount: milkEntryProvider.entries.length,
              itemBuilder: (context, index) {
                final entry = milkEntryProvider.entries[index];
                final vendor = vendorProvider.getVendorById(entry.vendorId);

                return MilkEntryCard(
                  entry: entry,
                  vendorName: vendor?.name ?? 'Unknown',
                  onEdit: () {
                    Navigator.of(context).pushNamed(
                      '/edit-entry',
                      arguments: entry,
                    );
                  },
                  onDelete: () {
                    _showDeleteDialog(
                      context,
                      'Delete Entry',
                      'Are you sure you want to delete this entry?',
                      () {
                        milkEntryProvider.deleteEntry(entry.id);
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
