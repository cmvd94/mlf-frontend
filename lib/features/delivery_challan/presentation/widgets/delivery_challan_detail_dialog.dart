import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import '../../domain/entities/delivery_challan_entity.dart';
import 'delivery_challan_dialog.dart';

class DeliveryChallanDetailDialog extends StatelessWidget {
  final DeliveryChallanEntity challan;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const DeliveryChallanDetailDialog({
    super.key,
    required this.challan,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final localDate = challan.date.toLocal();
    final formattedDate =
        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';
    final isDesktop = MediaQuery.of(context).size.width >= 900;
    final isMobile = MediaQuery.of(context).size.width < 700;

    return Dialog(
      insetPadding: isMobile
          ? const EdgeInsets.symmetric(horizontal: 8, vertical: 12)
          : const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: isDesktop ? 960 : double.infinity,
        padding: EdgeInsets.all(isMobile ? 12 : 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.local_shipping_outlined, color: AppColors.primary, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${challan.type.label}: ${challan.displayDocNumber}',
                                style: TextStyle(
                                  fontSize: isMobile ? 16 : 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Dated: $formattedDate • ${challan.isGst ? "GST Mode" : "Non-GST"}${challan.companyGodown?.name.isNotEmpty == true ? " • Godown: ${challan.companyGodown!.name}" : ""}',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text('Print Challan'),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => DeliveryChallanDialog(challan: challan),
                          );
                        },
                      ),
                      if (!challan.isFromStockTransfer && onEdit != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                          tooltip: 'Edit DC',
                          onPressed: () {
                            Navigator.pop(context);
                            onEdit!();
                          },
                        ),
                      ],
                      if (!challan.isFromStockTransfer && onDelete != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.error),
                          tooltip: 'Delete DC',
                          onPressed: () {
                            Navigator.pop(context);
                            onDelete!();
                          },
                        ),
                      ],
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 24),

              if (challan.isFromStockTransfer) ...[
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.link_outlined, color: Colors.amber.shade900, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Generated from Stock Transfer ${challan.stockTransferNumber.isNotEmpty ? "#${challan.stockTransferNumber}" : ""}. To modify or delete this Delivery Challan, please update or delete the Stock Transfer in the Stock Transfer tab.',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: Colors.amber.shade900),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Consignor & Consignee Info Boxes OR Process Details Box
              if (challan.type.isProcessProgram) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.indigo.shade50.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.indigo.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            challan.type == ProcessProgramType.dyeingProgram
                                ? Icons.color_lens_outlined
                                : Icons.precision_manufacturing_outlined,
                            size: 18,
                            color: Colors.indigo,
                          ),
                          const SizedBox(width: 6),
                          Text(challan.type.partySectionTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.indigo)),
                          const Spacer(),
                          if (challan.knittingDetails?.orderNo.isNotEmpty == true)
                            Text('Order: ${challan.knittingDetails!.orderNo}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        challan.knittingDetails?.knitterName.isNotEmpty == true
                            ? challan.knittingDetails!.knitterName
                            : (challan.consignee.name.isNotEmpty
                                ? challan.consignee.name
                                : (challan.type == ProcessProgramType.dyeingProgram ? 'Dyeing Unit' : 'Knitting Unit')),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      if (challan.knittingDetails?.address.isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Text(challan.knittingDetails!.address, style: const TextStyle(fontSize: 12)),
                      ],
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 14,
                        runSpacing: 4,
                        children: [
                          if (challan.knittingDetails?.phone.isNotEmpty == true)
                            Text('Phone: ${challan.knittingDetails!.phone}', style: const TextStyle(fontSize: 12)),
                          if (challan.knittingDetails?.gstin.isNotEmpty == true)
                            Text('GSTIN: ${challan.knittingDetails!.gstin}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          if (challan.knittingDetails?.fabricType.isNotEmpty == true)
                            Text('Fabric: ${challan.knittingDetails!.fabricType}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.indigo)),
                          if (challan.knittingDetails?.color.isNotEmpty == true)
                            Text('Color: ${challan.knittingDetails!.color}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.deepPurple)),
                        ],
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.outbox, size: 16, color: Colors.blue),
                                SizedBox(width: 6),
                                Text('Consignor / Dispatch From', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(challan.consignor.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            if (challan.consignor.address.isNotEmpty) Text(challan.consignor.address, style: const TextStyle(fontSize: 12)),
                            Text('State: ${challan.consignor.state}', style: const TextStyle(fontSize: 12)),
                            if (challan.consignor.gstin.isNotEmpty) Text('GSTIN: ${challan.consignor.gstin}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            if (challan.consignor.phone.isNotEmpty) Text('Phone: ${challan.consignor.phone}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Icon(Icons.move_to_inbox, size: 16, color: Colors.green),
                                SizedBox(width: 6),
                                Text('Consignee / Deliver To', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(challan.consignee.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            if (challan.consignee.address.isNotEmpty) Text(challan.consignee.address, style: const TextStyle(fontSize: 12)),
                            Text('State: ${challan.consignee.state}', style: const TextStyle(fontSize: 12)),
                            if (challan.consignee.gstin.isNotEmpty) Text('GSTIN: ${challan.consignee.gstin}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            if (challan.consignee.phone.isNotEmpty) Text('Phone: ${challan.consignee.phone}', style: const TextStyle(fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              // Items Table (for Delivery Challan or if Process Program has items)
              if (!challan.type.isProcessProgram || challan.items.isNotEmpty) ...[
                Text('Items in ${challan.type.label}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Table(
                      columnWidths: const {
                        0: FlexColumnWidth(1),
                        1: FlexColumnWidth(5),
                        2: FlexColumnWidth(2),
                        3: FlexColumnWidth(2.5),
                        4: FlexColumnWidth(2.5),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: Colors.grey.shade100),
                          children: const [
                            Padding(padding: EdgeInsets.all(8), child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            Padding(padding: EdgeInsets.all(8), child: Text('HSN/SAC', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            Padding(padding: EdgeInsets.all(8), child: Text('UOM Qty', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            Padding(padding: EdgeInsets.all(8), child: Text('Quantity', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          ],
                        ),
                        ...challan.items.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final it = entry.value;
                          final uomStr = it.uomQuantity > 0
                              ? '${it.uomQuantity % 1 == 0 ? it.uomQuantity.toInt() : it.uomQuantity.toStringAsFixed(2)} ${it.uomSymbol}'
                              : '-';
                          final qtyStr = '${it.quantity % 1 == 0 ? it.quantity.toInt() : it.quantity.toStringAsFixed(2)} ${it.perSymbol}';

                          return TableRow(
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: Colors.grey.shade200)),
                            ),
                            children: [
                              Padding(padding: const EdgeInsets.all(8), child: Text('$idx', style: const TextStyle(fontSize: 12))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(it.itemName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(it.hsnCode.isNotEmpty ? it.hsnCode : '-', style: const TextStyle(fontSize: 12))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(uomStr, textAlign: TextAlign.right, style: const TextStyle(fontSize: 12))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(qtyStr, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],

              // Process Settings Details (if Process Program and has settings)
              if (challan.type.isProcessProgram && challan.knittingSettings.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(challan.type.settingsTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.indigo)),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.indigo.shade200),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Table(
                      columnWidths: challan.type.requiresGauge
                          ? const {
                              0: FlexColumnWidth(0.8),
                              1: FlexColumnWidth(4),
                              2: FlexColumnWidth(1.5),
                              3: FlexColumnWidth(1.5),
                              4: FlexColumnWidth(2),
                              5: FlexColumnWidth(2),
                              6: FlexColumnWidth(3),
                            }
                          : const {
                              0: FlexColumnWidth(0.8),
                              1: FlexColumnWidth(4),
                              2: FlexColumnWidth(1.5),
                              3: FlexColumnWidth(2),
                              4: FlexColumnWidth(2),
                              5: FlexColumnWidth(3),
                            },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: Colors.indigo.shade50),
                          children: [
                            const Padding(padding: EdgeInsets.all(8), child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            const Padding(padding: EdgeInsets.all(8), child: Text('Setting / Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            const Padding(padding: EdgeInsets.all(8), child: Text('Dia', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            if (challan.type.requiresGauge)
                              const Padding(padding: EdgeInsets.all(8), child: Text('Gauge', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            const Padding(padding: EdgeInsets.all(8), child: Text('Loop Length', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            const Padding(padding: EdgeInsets.all(8), child: Text('Value', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                            const Padding(padding: EdgeInsets.all(8), child: Text('Remarks', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
                          ],
                        ),
                        ...challan.knittingSettings.asMap().entries.map((entry) {
                          final idx = entry.key + 1;
                          final st = entry.value;
                          return TableRow(
                            decoration: BoxDecoration(
                              border: Border(top: BorderSide(color: Colors.indigo.shade100)),
                            ),
                            children: [
                              Padding(padding: const EdgeInsets.all(8), child: Text('$idx', style: const TextStyle(fontSize: 11))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(st.description.isNotEmpty ? st.description : '-', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(st.dia.isNotEmpty ? st.dia : '-', style: const TextStyle(fontSize: 11))),
                              if (challan.type.requiresGauge)
                                Padding(padding: const EdgeInsets.all(8), child: Text(st.gauge.isNotEmpty ? st.gauge : '-', style: const TextStyle(fontSize: 11))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(st.loopLength.isNotEmpty ? st.loopLength : '-', style: const TextStyle(fontSize: 11))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(st.value.isNotEmpty ? st.value : '-', style: const TextStyle(fontSize: 11))),
                              Padding(padding: const EdgeInsets.all(8), child: Text(st.remarks.isNotEmpty ? st.remarks : '-', style: const TextStyle(fontSize: 11))),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),

              // Total Summary & Extra Info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (challan.vehicleNo.isNotEmpty) Text('Vehicle No.: ${challan.vehicleNo}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      if (challan.narration.isNotEmpty) Text('Narration: ${challan.narration}', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                    ),
                    child: Text(
                      'Total Quantity: ${challan.totalQuantity % 1 == 0 ? challan.totalQuantity.toInt() : challan.totalQuantity.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryDark),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef ProcessProgramDetailDialog = DeliveryChallanDetailDialog;
