import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import 'package:milkmanagment/models/index.dart';

class PdfInvoiceService {
  Future<void> generateAndPrintInvoice({
    required Vendor vendor,
    required List<MilkEntry> entries,
    required DateTime startDate,
    required DateTime endDate,
    required Map<MilkType, double> milkTypeBreakdown,
    required Map<MilkType, double> amountBreakdown,
    required double totalLiters,
    required double totalAmount,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            children: [
              _buildHeader(),
              pw.SizedBox(height: 20),
              _buildVendorInfo(vendor),
              pw.SizedBox(height: 20),
              _buildBillingPeriod(startDate, endDate),
              pw.SizedBox(height: 20),
              _buildEntriesTable(entries),
              pw.SizedBox(height: 20),
              _buildMilkTypeBreakdown(milkTypeBreakdown, amountBreakdown),
              pw.SizedBox(height: 20),
              _buildTotals(totalLiters, totalAmount),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  Future<void> downloadInvoice({
    required Vendor vendor,
    required List<MilkEntry> entries,
    required DateTime startDate,
    required DateTime endDate,
    required Map<MilkType, double> milkTypeBreakdown,
    required Map<MilkType, double> amountBreakdown,
    required double totalLiters,
    required double totalAmount,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            children: [
              _buildHeader(),
              pw.SizedBox(height: 20),
              _buildVendorInfo(vendor),
              pw.SizedBox(height: 20),
              _buildBillingPeriod(startDate, endDate),
              pw.SizedBox(height: 20),
              _buildEntriesTable(entries),
              pw.SizedBox(height: 20),
              _buildMilkTypeBreakdown(milkTypeBreakdown, amountBreakdown),
              pw.SizedBox(height: 20),
              _buildTotals(totalLiters, totalAmount),
            ],
          );
        },
      ),
    );

    await Printing.sharePdf(
      bytes: await pdf.save(),
      filename: 'invoice_${vendor.name}_${DateFormat('yyyy-MM-dd').format(DateTime.now())}.pdf',
    );
  }

  pw.Widget _buildHeader() {
    return pw.Column(
      children: [
        pw.Text(
          'INVOICE',
          style: pw.TextStyle(
            fontSize: 24,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text(
          'Milk Vendor Management System',
          style: const pw.TextStyle(fontSize: 12),
        ),
      ],
    );
  }

  pw.Widget _buildVendorInfo(Vendor vendor) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Vendor Details',
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text('Name: ${vendor.name}'),
        pw.Text('Phone: ${vendor.phone}'),
        pw.Text('Email: ${vendor.email}'),
        pw.Text('Address: ${vendor.address}'),
        pw.Text('Bank: ${vendor.bankName}'),
        pw.Text('Account: ${vendor.accountNumber}'),
      ],
    );
  }

  pw.Widget _buildBillingPeriod(DateTime startDate, DateTime endDate) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Billing Period',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.Text('From: ${dateFormat.format(startDate)}'),
        pw.Text('To: ${dateFormat.format(endDate)}'),
      ],
    );
  }

  pw.Widget _buildEntriesTable(List<MilkEntry> entries) {
    final dateFormat = DateFormat('yyyy-MM-dd');
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Milk Entries',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey300),
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Date', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Type', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Qty (L)', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Rate', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
              ],
            ),
            ...entries.map((entry) {
              return pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(dateFormat.format(entry.entryDate)),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(entry.milkType.name.toUpperCase()),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text('${entry.liters.toStringAsFixed(2)}'),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text('${entry.pricePerLiter.toStringAsFixed(2)}'),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text('${entry.totalAmount.toStringAsFixed(2)}'),
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildMilkTypeBreakdown(
    Map<MilkType, double> milkTypeBreakdown,
    Map<MilkType, double> amountBreakdown,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'Milk Type Breakdown',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Table(
          border: pw.TableBorder.all(),
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: PdfColors.grey300),
              children: [
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Type', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Liters', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text('Amount', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
              ],
            ),
            ...MilkType.values.map((type) {
              return pw.TableRow(
                children: [
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(type.name.toUpperCase()),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text('${(milkTypeBreakdown[type] ?? 0).toStringAsFixed(2)}'),
                  ),
                  pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text('${(amountBreakdown[type] ?? 0).toStringAsFixed(2)}'),
                  ),
                ],
              );
            }).toList(),
          ],
        ),
      ],
    );
  }

  pw.Widget _buildTotals(double totalLiters, double totalAmount) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.end,
      children: [
        pw.Divider(),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text('Total Liters: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            pw.Text('${totalLiters.toStringAsFixed(2)} L'),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.end,
          children: [
            pw.Text('Grand Total: ', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
            pw.Text('${totalAmount.toStringAsFixed(2)}', style: const pw.TextStyle(fontSize: 14)),
          ],
        ),
      ],
    );
  }
}
