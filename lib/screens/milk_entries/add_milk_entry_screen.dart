import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:milkmanagment/models/index.dart';
import 'package:milkmanagment/providers/index.dart';
import 'package:milkmanagment/widgets/index.dart';

class AddMilkEntryScreen extends StatefulWidget {
  const AddMilkEntryScreen({Key? key}) : super(key: key);

  @override
  State<AddMilkEntryScreen> createState() => _AddMilkEntryScreenState();
}

class _AddMilkEntryScreenState extends State<AddMilkEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _litersController = TextEditingController();
  final _pricePerLiterController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedVendorId;
  MilkType _selectedMilkType = MilkType.cow;
  DateTime _selectedDate = DateTime.now();
  Session? _selectedSession;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vendorProvider = context.read<VendorProvider>();
      // Ensure vendors are loaded
      vendorProvider.loadVendors().then((_) {
        final vendors = vendorProvider.vendors;
        if (vendors.isNotEmpty && _selectedVendorId == null) {
          setState(() {
            _selectedVendorId = vendors.first.id;
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _litersController.dispose();
    _pricePerLiterController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Milk Entry'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer2<MilkEntryProvider, VendorProvider>(
            builder: (context, milkEntryProvider, vendorProvider, _) {
              return Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildVendorDropdown(vendorProvider.vendors),
                    const SizedBox(height: 16),
                    _buildMilkTypeDropdown(),
                    const SizedBox(height: 16),
                    _buildDatePicker(context),
                    const SizedBox(height: 16),
                    _buildSessionDropdown(),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Liters',
                      hint: 'Enter quantity in liters',
                      controller: _litersController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: const Icon(Icons.local_drink),
                      onChanged: (_) => _calculateTotal(),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Liters is required';
                        }
                        if (double.tryParse(value!) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Price per Liter (₹)',
                      hint: 'Enter price per liter',
                      controller: _pricePerLiterController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: const Icon(Icons.currency_rupee),
                      onChanged: (_) => _calculateTotal(),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Price is required';
                        }
                        if (double.tryParse(value!) == null) {
                          return 'Enter a valid number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Amount:',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '₹${_calculateTotalAmount().toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Notes (Optional)',
                      hint: 'Add any notes',
                      controller: _notesController,
                      maxLines: 3,
                      prefixIcon: const Icon(Icons.note),
                    ),
                    const SizedBox(height: 24),
                    if (milkEntryProvider.error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          border: Border.all(color: Colors.red),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          milkEntryProvider.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    CustomButton(
                      label: 'Add Entry',
                      isLoading: milkEntryProvider.isLoading,
                      onPressed: () async {
                        if (_formKey.currentState!.validate() &&
                            _selectedVendorId != null) {
                          final entry = MilkEntry(
                            vendorId: _selectedVendorId!,
                            milkType: _selectedMilkType,
                            liters: double.parse(_litersController.text),
                            pricePerLiter:
                                double.parse(_pricePerLiterController.text),
                            totalAmount: _calculateTotalAmount(),
                            entryDate: _selectedDate,
                            session: _selectedSession,
                            notes: _notesController.text,
                          );

                          final success =
                              await milkEntryProvider.addEntry(entry);

                          if (success && mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Entry added successfully'),
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVendorDropdown(List<Vendor> vendors) {
    if (vendors.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.withOpacity(0.1),
          border: Border.all(color: Colors.orange),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              'No vendors available',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            CustomButton(
              label: 'Add Vendor',
              height: 40,
              onPressed: () {
                Navigator.of(context).pushNamed('/add-vendor');
              },
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Vendor',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedVendorId,
          items: vendors
              .map((vendor) => DropdownMenuItem(
                    value: vendor.id,
                    child: Text(vendor.name),
                  ))
              .toList(),
          onChanged: (value) {
            setState(() => _selectedVendorId = value);
          },
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMilkTypeDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Milk Type',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<MilkType>(
          value: _selectedMilkType,
          items: MilkType.values
              .map((type) => DropdownMenuItem(
                    value: type,
                    child: Text(type.name.toUpperCase()),
                  ))
              .toList(),
          onChanged: (value) {
            setState(() => _selectedMilkType = value ?? MilkType.cow);
          },
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Entry Date',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _selectedDate,
              firstDate: DateTime.now().subtract(const Duration(days: 365)),
              lastDate: DateTime.now(),
            );
            if (picked != null) {
              setState(() => _selectedDate = picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Icon(Icons.calendar_today),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSessionDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Session (Optional)',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Session?>(
          value: _selectedSession,
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('None'),
            ),
            ...Session.values
                .map((session) => DropdownMenuItem(
                      value: session,
                      child: Text(session.name.toUpperCase()),
                    ))
                .toList(),
          ],
          onChanged: (value) {
            setState(() => _selectedSession = value);
          },
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  void _calculateTotal() {
    setState(() {});
  }

  double _calculateTotalAmount() {
    final liters = double.tryParse(_litersController.text) ?? 0;
    final price = double.tryParse(_pricePerLiterController.text) ?? 0;
    return liters * price;
  }
}
