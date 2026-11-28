import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import '../../domain/entities/purchase_order_entity.dart';
import 'purchase_order_bill_dialog.dart';

class PurchaseOrderDetailDialog extends StatelessWidget {
  final PurchaseOrderEntity purchaseOrder;

  const PurchaseOrderDetailDialog({super.key, required this.purchaseOrder});

  @override
  Widget build(BuildContext context) {
    final localDate = purchaseOrder.date.toLocal();
    final dateStr =
        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';

    final items = purchaseOrder.items;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : 20,
        vertical: isMobile ? 12 : 24,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920, maxHeight: 760),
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
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.assignment, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Purchase Order: ${purchaseOrder.poNumber}',
                          style: TextStyle(fontSize: isMobile ? 16 : 18, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Issued on $dateStr ${purchaseOrder.createdByName.isNotEmpty ? "by ${purchaseOrder.createdByName}" : ""}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.print_outlined, color: AppColors.primary),
                    tooltip: 'Print Purchase Order',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => PurchaseOrderBillDialog(purchaseOrder: purchaseOrder),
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

              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Overview Card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Order Details',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                              ),
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 24,
                                runSpacing: 12,
                                children: [
                                  _infoItem('Party Name', purchaseOrder.partyName, subtitle: purchaseOrder.partyCode),
                                  _infoItem('Purchase Type', purchaseOrder.purchaseTypeName),
                                  _infoItem('Company Godown', purchaseOrder.companyGodownName, subtitle: purchaseOrder.companyGodownCode),
                                  _infoItem('Total Items', '${items.length} items'),
                                  _infoItem('Total Actual Qty', purchaseOrder.totalActualQuantity.toStringAsFixed(2)),
                                  _infoItem('Total Billed Qty', purchaseOrder.totalBilledQuantity.toStringAsFixed(2)),
                                ],
                              ),
                              if (purchaseOrder.notes.isNotEmpty) ...[
                                const Divider(height: 20),
                                Text(
                                  'Notes: ${purchaseOrder.notes}',
                                  style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Items Table
                      const Text(
                        'Items List',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                      ),
                      const SizedBox(height: 8),
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: Colors.grey.shade200),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                            columnSpacing: 16,
                            horizontalMargin: 12,
                            columns: const [
                              DataColumn(label: Text('#', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Item', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('DC #', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Lot #', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Actual Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Billed Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('UOM', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('UOM Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Rate', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Per', style: TextStyle(fontWeight: FontWeight.bold))),
                              DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: List.generate(items.length, (idx) {
                              final it = items[idx];
                              return DataRow(
                                cells: [
                                  DataCell(Text('${idx + 1}')),
                                  DataCell(
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(it.itemName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                        if (it.itemCode.isNotEmpty)
                                          Text(it.itemCode, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                      ],
                                    ),
                                  ),
                                  DataCell(Text(it.dcNo.isNotEmpty ? it.dcNo : '-')),
                                  DataCell(Text(it.lotNo.isNotEmpty ? it.lotNo : '-')),
                                  DataCell(Text(it.actualQuantity.toStringAsFixed(2))),
                                  DataCell(Text(it.billedQuantity.toStringAsFixed(2))),
                                  DataCell(Text(it.uomSymbol.isNotEmpty ? it.uomSymbol : '-')),
                                  DataCell(Text(it.uomQuantity.toStringAsFixed(2))),
                                  DataCell(Text('₹${it.rate.toStringAsFixed(2)}')),
                                  DataCell(Text(it.perSymbol.isNotEmpty ? it.perSymbol : '-')),
                                  DataCell(
                                    Text(
                                      '₹${it.amount.toStringAsFixed(2)}',
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Financial Summary
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          width: 320,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  const Expanded(child: Text('Subtotal:', style: TextStyle(fontSize: 13))),
                                  Text('₹${purchaseOrder.subTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                                ],
                              ),
                              if (purchaseOrder.isGstBill) ...[
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(child: Text('GST (${purchaseOrder.gstPercentage.toStringAsFixed(0)}%):', style: const TextStyle(fontSize: 13, color: AppColors.primary))),
                                    Text('₹${purchaseOrder.gstAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
                                  ],
                                ),
                              ],
                              const Divider(height: 16),
                              Row(
                                children: [
                                  const Expanded(child: Text('Total Amount:', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))),
                                  Text(
                                    '₹${purchaseOrder.totalAmount.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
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

              const Divider(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoItem(String label, String value, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value.isNotEmpty ? value : '-',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        if (subtitle != null && subtitle.isNotEmpty)
          Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}
