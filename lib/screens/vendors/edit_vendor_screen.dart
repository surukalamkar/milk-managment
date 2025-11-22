import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:milkmanagment/models/vendor.dart';
import 'package:milkmanagment/providers/vendor_provider.dart';
import 'package:milkmanagment/widgets/index.dart';

class EditVendorScreen extends StatefulWidget {
  final Vendor vendor;

  const EditVendorScreen({Key? key, required this.vendor}) : super(key: key);

  @override
  State<EditVendorScreen> createState() => _EditVendorScreenState();
}

class _EditVendorScreenState extends State<EditVendorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _addressController;
  late TextEditingController _accountNumberController;
  late TextEditingController _bankNameController;
  late TextEditingController _cowRateController;
  late TextEditingController _buffaloRateController;
  late TextEditingController _goatRateController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.vendor.name);
    _phoneController = TextEditingController(text: widget.vendor.phone);
    _emailController = TextEditingController(text: widget.vendor.email);
    _addressController = TextEditingController(text: widget.vendor.address);
    _accountNumberController =
        TextEditingController(text: widget.vendor.accountNumber);
    _bankNameController = TextEditingController(text: widget.vendor.bankName);
    _cowRateController = TextEditingController(text: widget.vendor.cowRate.toString());
    _buffaloRateController = TextEditingController(text: widget.vendor.buffaloRate.toString());
    _goatRateController = TextEditingController(text: widget.vendor.goatRate.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _accountNumberController.dispose();
    _bankNameController.dispose();
    _cowRateController.dispose();
    _buffaloRateController.dispose();
    _goatRateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Vendor'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Consumer<VendorProvider>(
            builder: (context, vendorProvider, _) {
              return Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomTextField(
                      label: 'Vendor Name',
                      hint: 'Enter vendor name',
                      controller: _nameController,
                      prefixIcon: const Icon(Icons.person),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Vendor name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Phone Number',
                      hint: 'Enter phone number',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: const Icon(Icons.phone),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Phone number is required';
                        }
                        if (value!.length < 10) {
                          return 'Phone number must be at least 10 digits';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Email',
                      hint: 'Enter email address',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: const Icon(Icons.email),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Email is required';
                        }
                        if (!value!.contains('@')) {
                          return 'Enter a valid email';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Address',
                      hint: 'Enter address',
                      controller: _addressController,
                      maxLines: 3,
                      prefixIcon: const Icon(Icons.location_on),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Address is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Bank Account Number',
                      hint: 'Enter account number',
                      controller: _accountNumberController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.account_balance),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Account number is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Bank Name',
                      hint: 'Enter bank name',
                      controller: _bankNameController,
                      prefixIcon: const Icon(Icons.business),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Bank name is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Default Rates (per liter)',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Cow Milk Rate',
                      hint: 'Enter cow milk rate',
                      controller: _cowRateController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.attach_money),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Buffalo Milk Rate',
                      hint: 'Enter buffalo milk rate',
                      controller: _buffaloRateController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.attach_money),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(
                      label: 'Goat Milk Rate',
                      hint: 'Enter goat milk rate',
                      controller: _goatRateController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.attach_money),
                    ),
                    const SizedBox(height: 24),
                    if (vendorProvider.error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.1),
                          border: Border.all(color: Colors.red),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          vendorProvider.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    CustomButton(
                      label: 'Update Vendor',
                      isLoading: vendorProvider.isLoading,
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final updatedVendor = widget.vendor.copyWith(
                            name: _nameController.text,
                            phone: _phoneController.text,
                            email: _emailController.text,
                            address: _addressController.text,
                            accountNumber: _accountNumberController.text,
                            bankName: _bankNameController.text,
                            cowRate: double.tryParse(_cowRateController.text) ?? widget.vendor.cowRate,
                            buffaloRate: double.tryParse(_buffaloRateController.text) ?? widget.vendor.buffaloRate,
                            goatRate: double.tryParse(_goatRateController.text) ?? widget.vendor.goatRate,
                          );

                          final success = await vendorProvider.updateVendor(
                            updatedVendor,
                          );

                          if (success && mounted) {
                            Navigator.of(context).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vendor updated successfully'),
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
}
