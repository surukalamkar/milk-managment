import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:milkmanagment/providers/vendor_provider.dart';
import 'package:milkmanagment/widgets/index.dart';

class VendorListScreen extends ConsumerStatefulWidget {
  const VendorListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<VendorListScreen> createState() => _VendorListScreenState();
}

class _VendorListScreenState extends ConsumerState<VendorListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(vendorProvider.notifier).loadVendors();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vendorState = ref.watch(vendorProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendors'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              context.push('/add-vendor');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() => _searchQuery = value.toLowerCase());
              },
              decoration: InputDecoration(
                hintText: 'Search vendors...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Expanded(
            child: vendorState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildVendorList(vendorState),
          ),
        ],
      ),
    );
  }

  Widget _buildVendorList(VendorState vendorState) {
    final filteredVendors = vendorState.vendors
        .where((vendor) =>
            vendor.name.toLowerCase().contains(_searchQuery) ||
            vendor.phone.contains(_searchQuery) ||
            vendor.email.toLowerCase().contains(_searchQuery))
        .toList();

    if (filteredVendors.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.person_outline,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isEmpty ? 'No vendors yet' : 'No vendors found',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            if (_searchQuery.isEmpty) ...[
              const SizedBox(height: 16),
              CustomButton(
                label: 'Add First Vendor',
                width: 200,
                onPressed: () {
                  Navigator.of(context).pushNamed('/add-vendor');
                },
              ),
            ],
          ],
        )
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        await ref.read(vendorProvider.notifier).loadVendors();
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: filteredVendors.length,
        itemBuilder: (context, index) {
          final vendor = filteredVendors[index];
          return VendorCard(
            vendor: vendor,
            onEdit: () {
              context.push('/edit-vendor', extra: vendor);
            },
            onDelete: () {
              _showDeleteDialog(
                context,
                vendor.name,
                () {
                  ref.read(vendorProvider.notifier).deleteVendor(vendor.id);
                  Navigator.pop(context);
                },
              );
            },
            onTap: () {
              context.push('/vendor-details', extra: vendor.id);
            },
          );
        },
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    String vendorName,
    VoidCallback onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Vendor'),
        content: Text('Are you sure you want to delete $vendorName?'),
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
