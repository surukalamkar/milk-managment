import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/providers/index.dart';
import 'package:milkmanagment/services/index.dart';
import 'package:milkmanagment/widgets/index.dart';

class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  late BillingService _billingService;
  late PdfInvoiceService _pdfService;
  Vendor? _selectedVendor;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  List<MilkEntry>? _invoiceEntries;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _billingService = BillingService();
    _pdfService = PdfInvoiceService();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Billing & Invoice'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildVendorSelection(),
              const SizedBox(height: 20),
              _buildDateRangeSelection(),
              const SizedBox(height: 20),
              if (_invoiceEntries != null) ...[
                _buildInvoicePreview(),
                const SizedBox(height: 20),
              ],
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVendorSelection() {
    return Consumer(
      builder: (context, ref, _) {
        final vendorState = ref.watch(vendorProvider);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Vendor',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            DropdownButton<Vendor>(
              isExpanded: true,
              value: _selectedVendor,
              hint: const Text('Choose a vendor'),
              items: vendorState.vendors.map((vendor) {
                return DropdownMenuItem(
                  value: vendor,
                  child: Text(vendor.name),
                );
              }).toList(),
              onChanged: (vendor) {
                setState(() {
                  _selectedVendor = vendor;
                  _invoiceEntries = null;
                });
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateRangeSelection() {
    final dateFormat = DateFormat('yyyy-MM-dd');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Date Range',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: _pickStartDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('From', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        dateFormat.format(_startDate),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Icon(Icons.arrow_forward),
            const SizedBox(width: 10),
            Expanded(
              child: InkWell(
                onTap: _pickEndDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('To', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        dateFormat.format(_endDate),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInvoicePreview() {
    if (_invoiceEntries!.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Text('No entries found for selected period'),
        ),
      );
    }

    final totalAmount = _invoiceEntries!.fold<double>(
      0,
      (sum, entry) => sum + entry.totalAmount,
    );
    final totalLiters = _invoiceEntries!.fold<double>(
      0,
      (sum, entry) => sum + entry.liters,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice Summary - ${_selectedVendor?.name ?? ""}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            _buildEntryTable(),
            const SizedBox(height: 15),
            Divider(),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Liters:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${totalLiters.toStringAsFixed(2)} L'),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Grand Total:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEntryTable() {
    final dateFormat = DateFormat('yyyy-MM-dd');
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Type')),
          DataColumn(label: Text('Qty (L)')),
          DataColumn(label: Text('Rate')),
          DataColumn(label: Text('Amount')),
        ],
        rows: _invoiceEntries!.map((entry) {
          return DataRow(cells: [
            DataCell(Text(dateFormat.format(entry.entryDate))),
            DataCell(Text(entry.milkType.name.toUpperCase())),
            DataCell(Text(entry.liters.toStringAsFixed(2))),
            DataCell(Text(entry.pricePerLiter.toStringAsFixed(2))),
            DataCell(Text(entry.totalAmount.toStringAsFixed(2))),
          ]);
        }).toList(),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        if (_selectedVendor != null && _invoiceEntries == null)
          CustomButton(
            label: 'Generate Invoice',
            onPressed: _generateInvoice,
            isLoading: _isLoading,
          ),
        if (_invoiceEntries != null) ...[
          CustomButton(
            label: 'Print Invoice',
            onPressed: _printInvoice,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 10),
          CustomButton(
            label: 'Download Invoice',
            onPressed: _downloadInvoice,
            isLoading: _isLoading,
          ),
          const SizedBox(height: 10),
          CustomButton(
            label: 'Clear',
            onPressed: () {
              setState(() {
                _invoiceEntries = null;
              });
            },
          ),
        ],
      ],
    );
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2020),
      lastDate: _endDate,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        _invoiceEntries = null;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _endDate = picked;
        _invoiceEntries = null;
      });
    }
  }

  Future<void> _generateInvoice() async {
    if (_selectedVendor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a vendor')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final entries = await _billingService.getInvoiceEntries(
        _selectedVendor!.id,
        _startDate,
        _endDate,
      );
      setState(() {
        _invoiceEntries = entries;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> _printInvoice() async {
    if (_invoiceEntries == null || _selectedVendor == null) return;

    setState(() => _isLoading = true);
    try {
      final breakdown = await _billingService.getMilkTypeBreakdown(
        _selectedVendor!.id,
        _startDate,
        _endDate,
      );
      final amountBreakdown = await _billingService.getMilkTypeAmountBreakdown(
        _selectedVendor!.id,
        _startDate,
        _endDate,
      );
      final totalLiters = await _billingService.getTotalLiters(_invoiceEntries!);
      final totalAmount = await _billingService.getTotalAmount(_invoiceEntries!);

      await _pdfService.generateAndPrintInvoice(
        vendor: _selectedVendor!,
        entries: _invoiceEntries!,
        startDate: _startDate,
        endDate: _endDate,
        milkTypeBreakdown: breakdown,
        amountBreakdown: amountBreakdown,
        totalLiters: totalLiters,
        totalAmount: totalAmount,
      );
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invoice printed successfully')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error printing invoice: $e')),
      );
    }
  }

  Future<void> _downloadInvoice() async {
    if (_invoiceEntries == null || _selectedVendor == null) return;

    setState(() => _isLoading = true);
    try {
      final breakdown = await _billingService.getMilkTypeBreakdown(
        _selectedVendor!.id,
        _startDate,
        _endDate,
      );
      final amountBreakdown = await _billingService.getMilkTypeAmountBreakdown(
        _selectedVendor!.id,
        _startDate,
        _endDate,
      );
      final totalLiters = await _billingService.getTotalLiters(_invoiceEntries!);
      final totalAmount = await _billingService.getTotalAmount(_invoiceEntries!);

      await _pdfService.downloadInvoice(
        vendor: _selectedVendor!,
        entries: _invoiceEntries!,
        startDate: _startDate,
        endDate: _endDate,
        milkTypeBreakdown: breakdown,
        amountBreakdown: amountBreakdown,
        totalLiters: totalLiters,
        totalAmount: totalAmount,
      );
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invoice downloaded successfully')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error downloading invoice: $e')),
      );
    }
  }
}
