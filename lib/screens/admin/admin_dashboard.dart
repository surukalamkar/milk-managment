import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/providers/index.dart';
import 'package:milkmanagment/widgets/index.dart';
import 'package:intl/intl.dart';

class AdminDashboard extends ConsumerStatefulWidget {
  const AdminDashboard({super.key});
  @override
  ConsumerState<AdminDashboard> createState() => _AdminDashboardState();
}
class _AdminDashboardState extends ConsumerState<AdminDashboard> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(milkEntryProvider.notifier).loadEntriesByDateRange(_startDate, _endDate);
      ref.read(vendorProvider.notifier).syncVendors();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Panel'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Dashboard',),
              Tab(text: 'Vendors',),
              Tab(text: 'Entries',),
              Tab(text: 'Logs',),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildDashboard(),
            _buildVendorsTab(),
            _buildEntriesTab(),
            _buildLogsTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboard() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateRangeSelector(),
            const SizedBox(height: 24),
            _buildSummaryCards(),
            const SizedBox(height: 24),
            _buildTopVendors(),
            const SizedBox(height: 24),
            _buildMilkTypeBreakdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _startDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _startDate = picked);
                _refreshData();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('From', style: TextStyle(fontSize: 12)),
                  Text(
                    DateFormat('dd MMM yyyy').format(_startDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _endDate,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _endDate = picked);
                _refreshData();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('To', style: TextStyle(fontSize: 12)),
                  Text(
                    DateFormat('dd MMM yyyy').format(_endDate),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    return Consumer(
      builder: (context, ref, _) {
        final milkEntryState = ref.watch(milkEntryProvider);
        final totalLiters = milkEntryState.getTotalLiters();
        final totalAmount = milkEntryState.getTotalAmount();
        final totalEntries = milkEntryState.entries.length;
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            SummaryCard(
              title: 'Total Liters',
              value: totalLiters.toStringAsFixed(2),
              subtitle: 'in period',
              backgroundColor: Colors.blue.withOpacity(0.1),
              textColor: Colors.blue,
              icon: Icons.local_drink,
            ),
            SummaryCard(
              title: 'Total Amount',
              value: '₹${totalAmount.toStringAsFixed(2)}',
              subtitle: 'revenue',
              backgroundColor: Colors.green.withOpacity(0.1),
              textColor: Colors.green,
              icon: Icons.currency_rupee,
            ),
            SummaryCard(
              title: 'Total Entries',
              value: totalEntries.toString(),
              subtitle: 'in period',
              backgroundColor: Colors.purple.withOpacity(0.1),
              textColor: Colors.purple,
              icon: Icons.receipt,
            ),
            SummaryCard(
              title: 'Avg Per Entry',
              value: totalEntries > 0
                  ? '${(totalLiters / totalEntries).toStringAsFixed(2)}L'
                  : '0L',
              subtitle: 'liters',
              backgroundColor: Colors.orange.withOpacity(0.1),
              textColor: Colors.orange,
              icon: Icons.bar_chart,
            ),
          ],
        );
      },
    );
  }
  Widget _buildTopVendors() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
        'Top 5 Vendors',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Consumer(
          builder: (context, ref, _) {
            final milkEntryState = ref.watch(milkEntryProvider);
            final vendorState = ref.watch(vendorProvider);
            final vendorTotals = <String, (double, double)>{};

            for (var entry in milkEntryState.entries) {
              if (!vendorTotals.containsKey(entry.vendorId)) {
                vendorTotals[entry.vendorId] = (0, 0);
              }
              final current = vendorTotals[entry.vendorId]!;
              vendorTotals[entry.vendorId] = (
                current.$1 + entry.liters,
                current.$2 + entry.totalAmount
              );
            }

            final sorted = vendorTotals.entries.toList()
              ..sort((a, b) => b.value.$2.compareTo(a.value.$2));

            final topFive = sorted.take(5).toList();

            if (topFive.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No data available',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topFive.length,
              itemBuilder: (context, index) {
                final entry = topFive[index];
                final vendor = vendorState.getVendorById(entry.key);

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vendor?.name ?? 'Unknown',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${entry.value.$1.toStringAsFixed(2)}L | ₹${entry.value.$2.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '#${index + 1}',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildMilkTypeBreakdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Milk Type Breakdown',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Consumer(
          builder: (context, ref, _) {
            final milkEntryState = ref.watch(milkEntryProvider);
            final breakdown = milkEntryState.getLitersByType();
            final total = breakdown.values.fold(0.0, (a, b) => a + b);

            if (breakdown.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(
                    'No data available',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: breakdown.length,
              itemBuilder: (context, index) {
                final type = breakdown.keys.elementAt(index);
                final liters = breakdown[type]!;
                final percentage =
                    total > 0 ? (liters / total * 100) : 0.0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            type.name.toUpperCase(),
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '${percentage.toStringAsFixed(1)}%',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percentage / 100,
                          minHeight: 8,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${liters.toStringAsFixed(2)} L',
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildVendorsTab() {
    return Consumer(
      builder: (context, ref, _) {
        final vendorState = ref.watch(vendorProvider);
        if (vendorState.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: CustomButton(
                label: 'Export Vendors (CSV)',
                onPressed: () {
                  _exportVendorsCSV(vendorState.vendors);
                },
              ),
            ),
            Expanded(
              child: vendorState.vendors.isEmpty
                  ? Center(
                      child: Text(
                        'No vendors found',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: vendorState.vendors.length,
                      itemBuilder: (context, index) {
                        final vendor = vendorState.vendors[index];
                        return VendorCard(
                          vendor: vendor,
                          onEdit: () {},
                          onDelete: () {},
                          onTap: () {},
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildEntriesTab() {
    return Consumer(
      builder: (context, ref, _) {
        final milkEntryState = ref.watch(milkEntryProvider);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: CustomButton(
                label: 'Export Entries (CSV)',
                onPressed: () {
                  _exportEntriesCSV(milkEntryState.entries);
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: milkEntryState.entries.length,
                itemBuilder: (context, index) {
                  final entry = milkEntryState.entries[index];
                  return Card(
                    child: ListTile(
                      title: Text(entry.milkType.name.toUpperCase()),
                      subtitle: Text('${entry.liters}L @ ₹${entry.pricePerLiter}'),
                      trailing: Text('₹${entry.totalAmount}'),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLogsTab() {
    return Consumer(
      builder: (context, ref, _) {
        final syncState = ref.watch(syncProvider);
        final authState = ref.watch(authProvider);
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: ref.read(syncProvider.notifier).getSyncLogs(authState.user?.uid ?? ''),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(
                child: Text(
                  'No sync logs',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final log = snapshot.data![index];
                return Card(
                  child: ListTile(
                    title: Text(log['entityType'] ?? 'Unknown'),
                    subtitle: Text(log['status'] ?? 'Unknown'),
                    trailing: Text(
                      log['status'] == 'SYNCED'
                          ? '✓'
                          : log['status'] == 'FAILED'
                              ? '✗'
                              : '⏳',
                      style: TextStyle(
                        color: log['status'] == 'SYNCED'
                            ? Colors.green
                            : log['status'] == 'FAILED'
                                ? Colors.red
                                : Colors.orange,
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  void _refreshData() {
    ref.read(milkEntryProvider.notifier).loadEntriesByDateRange(_startDate, _endDate);
  }

  void _exportVendorsCSV(List<Vendor> vendors) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Name,Phone,Email,Address,Account Number,Bank,Total Liters,Total Amount,Date Created');

    for (var vendor in vendors) {
      buffer.writeln(
        '${vendor.id},${vendor.name},${vendor.phone},${vendor.email},${vendor.address},${vendor.accountNumber},${vendor.bankName},${vendor.totalLiters},${vendor.totalAmount},${vendor.createdAt}',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('CSV data prepared (implement file download)'),
      ),
    );
  }

  void _exportEntriesCSV(List<MilkEntry> entries) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Vendor ID,Milk Type,Liters,Price per Liter,Total Amount,Entry Date');

    for (var entry in entries) {
      buffer.writeln(
        '${entry.id},${entry.vendorId},${entry.milkType.name},${entry.liters},${entry.pricePerLiter},${entry.totalAmount},${entry.entryDate}',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('CSV data prepared (implement file download)'),
      ),
    );
  }
}
