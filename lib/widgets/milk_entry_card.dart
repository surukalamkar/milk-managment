import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:milkmanagment/models/milk_entry.dart';

class MilkEntryCard extends StatelessWidget {
  final MilkEntry entry;
  final String vendorName;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onTap;

  const MilkEntryCard({
    Key? key,
    required this.entry,
    required this.vendorName,
    required this.onEdit,
    required this.onDelete,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateFormatter = DateFormat('dd MMM yyyy');
    final typeColor = _getMilkTypeColor(entry.milkType);

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: typeColor.withOpacity(0.3),
          child: Text(
            entry.milkType.name[0].toUpperCase(),
            style: TextStyle(
              color: typeColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          vendorName,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('${entry.milkType.name.toUpperCase()} | ${entry.liters} L'),
            Text(
              '₹${entry.pricePerLiter}/L | Total: ₹${entry.totalAmount.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            Text(
              dateFormatter.format(entry.entryDate),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              onTap: onEdit,
              child: const Text('Edit'),
            ),
            PopupMenuItem(
              onTap: onDelete,
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getMilkTypeColor(MilkType type) {
    switch (type) {
      case MilkType.cow:
        return Colors.brown;
      case MilkType.buffalo:
        return Colors.grey;
      case MilkType.goat:
        return Colors.orange;
    }
  }
}
