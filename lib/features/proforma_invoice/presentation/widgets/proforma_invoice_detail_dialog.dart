import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import '../../domain/entities/proforma_invoice_entity.dart';
import 'proforma_invoice_bill_dialog.dart';

class ProformaInvoiceDetailDialog extends StatelessWidget {
  final ProformaInvoiceEntity proformaInvoice;

  const ProformaInvoiceDetailDialog({super.key, required this.proformaInvoice});

  @override
  Widget build(BuildContext context) {
    final pi = proformaInvoice;
    final localDate = pi.date.toLocal();
    final dateStr =
        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : 20,
        vertical: isMobile ? 12 : 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960, maxHeight: 780),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.description_outlined, color: Colors.blue, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Proforma Invoice: ${pi.proformaInvoiceNumber}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Date: $dateStr ${pi.createdByName.isNotEmpty ? "• Billed by: ${pi.createdByName}" : ""}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.print_outlined, color: AppColors.primary),
                    tooltip: 'Print / View Proforma Bill',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => ProformaInvoiceBillDialog(proformaInvoice: pi),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 20),

              // Scrollable body
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header details card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: Wrap(
                          spacing: 24,
                          runSpacing: 12,
                          children: [
                            _buildInfoItem('Customer / Party', pi.partyName, code: pi.partyCode),
                            if (pi.salesTypeName.isNotEmpty)
                              _buildInfoItem('Sales Type', pi.salesTypeName, code: pi.salesTypeCode),
                            if (pi.dcNo.isNotEmpty)
                              _buildInfoItem('DC Number', pi.dcNo),
                            if (pi.invoiceNo.isNotEmpty)
                              _buildInfoItem('Invoice / Ref #', pi.invoiceNo),
                            if (pi.companyGodownName.isNotEmpty)
                              _buildInfoItem('Company Godown', pi.companyGodownName, code: pi.companyGodownCode),
                            _buildInfoItem('GST Enabled', pi.isGstBill ? 'Yes (${pi.gstPercentage.toStringAsFixed(0)}%)' : 'No'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Items Table
                      const Text(
                        'Items Summary',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                              columns: const [
                                DataColumn(label: Text('#', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Godown', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Lot #', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Actual Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Billed Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold))),
                                DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                              ],
                              rows: pi.items.asMap().entries.map((entry) {
                                final i = entry.key;
                                final it = entry.value;
                                return DataRow(cells: [
                                  DataCell(Text('${i + 1}')),
                                  DataCell(Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(it.itemName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      if (it.itemCode.isNotEmpty)
                                        Text(it.itemCode, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                    ],
                                  )),
                                  DataCell(Text(it.godownName.isNotEmpty ? it.godownName : '-')),
                                  DataCell(Text(it.lotNo.isNotEmpty ? it.lotNo : '-')),
                                  DataCell(Text('${it.actualQuantity.toStringAsFixed(2)} ${it.perSymbol}')),
                                  DataCell(Text('${it.billedQuantity.toStringAsFixed(2)} ${it.perSymbol}')),
                                  DataCell(Text('₹ ${it.rate.toStringAsFixed(2)}')),
                                  DataCell(Text('₹ ${it.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold))),
                                ]);
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Totals & Notes
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (pi.notes.isNotEmpty) ...[
                                  const Text('Notes / Terms:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text(pi.notes, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.blue.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.blue.withValues(alpha: 0.2)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Sub Total: ₹ ${pi.subTotal.toStringAsFixed(2)}'),
                                if (pi.isGstBill) ...[
                                  const SizedBox(height: 4),
                                  Text('GST (${pi.gstPercentage.toStringAsFixed(0)}%): ₹ ${pi.gstAmount.toStringAsFixed(2)}'),
                                ],
                                const Divider(),
                                Text(
                                  'Grand Total: ₹ ${pi.totalAmount.toStringAsFixed(2)}',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, {String? code}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            if (code != null && code.isNotEmpty) ...[
              const SizedBox(width: 4),
              Text('($code)', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
            ],
          ],
        ),
      ],
    );
  }
}
