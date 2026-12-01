import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/di/service_locator.dart';
import 'package:mlf_frontend/core/utils/app_notification.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import '../../domain/entities/proforma_invoice_entity.dart';
import '../controllers/proforma_invoice_controller.dart';
import '../widgets/proforma_invoice_entry_dialog.dart';
import '../widgets/proforma_invoice_detail_dialog.dart';
import '../widgets/proforma_invoice_bill_dialog.dart';

class ProformaInvoicePage extends StatefulWidget {
  const ProformaInvoicePage({super.key});

  @override
  State<ProformaInvoicePage> createState() => _ProformaInvoicePageState();
}

class _ProformaInvoicePageState extends State<ProformaInvoicePage> {
  late final ProformaInvoiceController _piController;
  late final InventoryController _inventoryController;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _piController = sl<ProformaInvoiceController>();
    _inventoryController = sl<InventoryController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _piController.fetchProformaInvoices();
      _inventoryController.fetchMasters();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _horizontalScrollController.dispose();
    _verticalScrollController.dispose();
    super.dispose();
  }

  void _openCreateDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ProformaInvoiceEntryDialog(),
    );

    if (result == true && mounted) {
      _piController.fetchProformaInvoices(page: 1, reset: true);
    }
  }

  void _openEditDialog(ProformaInvoiceEntity pi) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProformaInvoiceEntryDialog(proformaInvoiceToEdit: pi),
    );

    if (result == true && mounted) {
      _piController.fetchProformaInvoices(page: _piController.currentPage, reset: true);
    }
  }

  void _openDetailDialog(ProformaInvoiceEntity pi) {
    showDialog(
      context: context,
      builder: (_) => ProformaInvoiceDetailDialog(proformaInvoice: pi),
    );
  }

  void _openBillDialog(ProformaInvoiceEntity pi) {
    showDialog(
      context: context,
      builder: (_) => ProformaInvoiceBillDialog(proformaInvoice: pi),
    );
  }

  void _confirmDelete(ProformaInvoiceEntity pi) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            SizedBox(width: 8),
            Text('Delete Proforma Invoice'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete Proforma Invoice "${pi.piNumber}"?\n\n'
          'Note: Proforma Invoices do not affect actual stock.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        final success = await _piController.deleteProformaInvoice(pi.id);
        if (mounted) {
          if (success) {
            AppNotification.showSuccess(
              context,
              _piController.successMessage ?? 'Proforma Invoice deleted successfully!',
            );
          } else if (_piController.errorMessage != null) {
            AppNotification.showError(context, _piController.errorMessage!);
          }
        }
      } catch (e) {
        if (mounted) {
          AppNotification.showError(context, 'Failed to delete Proforma Invoice: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    return AnimatedBuilder(
      animation: _piController,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.grey.shade50,
          body: Padding(
            padding: EdgeInsets.all(isMobile ? 12 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTopBar(isMobile),
                const SizedBox(height: 16),
                _buildFilterBar(isMobile),
                const SizedBox(height: 16),
                if (_piController.errorMessage != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline_rounded, color: AppColors.error, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _piController.errorMessage!,
                            style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16, color: AppColors.error),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => _piController.clearMessages(),
                        ),
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: _piController.isLoading && _piController.proformaInvoices.isEmpty
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                      : _piController.proformaInvoices.isEmpty
                          ? _buildEmptyState()
                          : _buildPITable(isMobile),
                ),
                if (_piController.proformaInvoices.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildPaginationBar(),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar(bool isMobile) {
    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.receipt_long, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Proforma Invoice (PI)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Create quotation and estimation invoices without altering inventory stock',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _openCreateDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Proforma Invoice', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                elevation: 1,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.receipt_long, color: AppColors.primary, size: 26),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Proforma Invoice Management (PI)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
                Text(
                  'Quotation & estimation billing — does not affect stock batches',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: _openCreateDialog,
          icon: const Icon(Icons.add, size: 20),
          label: const Text('New Proforma Invoice', style: TextStyle(fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 1,
          ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by PI #, Party name, Invoice #...',
                      hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                      prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.primary),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 16),
                              onPressed: () {
                                _searchController.clear();
                                _piController.setSearchQuery(null);
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    onSubmitted: (value) => _piController.setSearchQuery(value.trim().isEmpty ? null : value.trim()),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => _piController.setSearchQuery(
                  _searchController.text.trim().isEmpty ? null : _searchController.text.trim(),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('Search', style: TextStyle(fontSize: 13)),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh, color: AppColors.primary),
                onPressed: () {
                  _searchController.clear();
                  _piController.clearFilters();
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<String?>(
                  key: ValueKey(_piController.selectedSalesTypeId),
                  initialValue: _piController.selectedSalesTypeId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Sales Type', isDense: true),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All Types')),
                    ..._inventoryController.salesTypes.map((x) => DropdownMenuItem<String?>(value: x.id, child: Text(x.name, overflow: TextOverflow.ellipsis))),
                  ],
                  onChanged: _piController.setSalesTypeFilter,
                ),
              ),
              SizedBox(
                width: 200,
                child: DropdownButtonFormField<String?>(
                  key: ValueKey(_piController.selectedItemId),
                  initialValue: _piController.selectedItemId,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Item', isDense: true),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('All Items')),
                    ..._inventoryController.items.map((x) => DropdownMenuItem<String?>(value: x.id, child: Text(x.name, overflow: TextOverflow.ellipsis))),
                  ],
                  onChanged: _piController.setItemFilter,
                ),
              ),
              DropdownButtonFormField<bool?>(
                key: ValueKey(_piController.isGstFilter),
                initialValue: _piController.isGstFilter,
                decoration: const InputDecoration(labelText: 'Tax', isDense: true),
                items: const [
                  DropdownMenuItem<bool?>(value: null, child: Text('All')),
                  DropdownMenuItem<bool?>(value: true, child: Text('GST')),
                  DropdownMenuItem<bool?>(value: false, child: Text('Non-GST')),
                ],
                onChanged: _piController.setGstFilter,
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.date_range, size: 16),
                label: Text(_piController.fromDate != null && _piController.toDate != null
                    ? '${_piController.fromDate!.day}/${_piController.fromDate!.month} - ${_piController.toDate!.day}/${_piController.toDate!.month}'
                    : 'Current Month'),
                onPressed: () async {
                  final picked = await showDateRangePicker(context: context, firstDate: DateTime(2000), lastDate: DateTime(2100),
                    initialDateRange: _piController.fromDate != null && _piController.toDate != null
                        ? DateTimeRange(start: _piController.fromDate!, end: _piController.toDate!) : null);
                  if (picked != null) _piController.setDateRange(picked.start, picked.end);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'No Proforma Invoices Found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            'Create a new Proforma Invoice quotation using the button above.',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildPITable(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isMobile)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(Icons.swipe, size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Text(
                  'Swipe horizontally to view all columns & actions',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        Expanded(
          child: Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(color: Colors.grey.shade200),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Scrollbar(
                controller: _horizontalScrollController,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _horizontalScrollController,
                  scrollDirection: Axis.horizontal,
                  child: SingleChildScrollView(
                    controller: _verticalScrollController,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                      horizontalMargin: 16,
                      columnSpacing: 20,
                      columns: const [
                        DataColumn(label: Text('PI #', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Sales Type', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Party (Customer)', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('DC #', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Items Summary', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Total Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('GST Status', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Net Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: _piController.proformaInvoices.map((pi) {
                        final dateStr =
                            '${pi.date.day.toString().padLeft(2, '0')}/${pi.date.month.toString().padLeft(2, '0')}/${pi.date.year}';

                        final itemsDesc = pi.items
                            .map((i) => '${i.itemName} (${i.actualQuantity.toStringAsFixed(1)} ${i.perSymbol})')
                            .join(', ');

                        return DataRow(
                          cells: [
                            DataCell(
                              InkWell(
                                onTap: () => _openDetailDialog(pi),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      pi.piNumber,
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                    ),
                                    if (pi.invoiceNo.isNotEmpty)
                                      Text(
                                        'Inv: ${pi.invoiceNo}',
                                        style: const TextStyle(
                                            fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w600),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            DataCell(Text(dateStr)),
                            DataCell(Text(pi.salesTypeName.isNotEmpty ? pi.salesTypeName : '-')),
                            DataCell(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(pi.partyName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  if (pi.partyCode.isNotEmpty)
                                    Text(pi.partyCode,
                                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            DataCell(Text(pi.dcNo.isNotEmpty ? pi.dcNo : '-')),
                            DataCell(
                              SizedBox(
                                width: 180,
                                child: Text(
                                  itemsDesc.isNotEmpty ? itemsDesc : '-',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                pi.totalActualQuantity.toStringAsFixed(2),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: pi.isGstBill
                                      ? AppColors.primary.withValues(alpha: 0.1)
                                      : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  pi.isGstBill ? 'GST (${pi.gstPercentage.toStringAsFixed(0)}%)' : 'Non-GST',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: pi.isGstBill ? AppColors.primary : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '₹${pi.totalAmount.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.print_outlined, size: 18, color: AppColors.primary),
                                    tooltip: 'Print Quotation / Bill',
                                    onPressed: () => _openBillDialog(pi),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primary),
                                    tooltip: 'View Details',
                                    onPressed: () => _openDetailDialog(pi),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.blue),
                                    tooltip: 'Edit PI',
                                    onPressed: () => _openEditDialog(pi),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                    tooltip: 'Delete PI',
                                    onPressed: () => _confirmDelete(pi),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaginationBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Showing page ${_piController.currentPage} of ${_piController.totalPages} (${_piController.totalCount} total)',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: _piController.currentPage > 1
                  ? () => _piController.fetchProformaInvoices(page: _piController.currentPage - 1)
                  : null,
            ),
            Text(
              '${_piController.currentPage}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _piController.currentPage < _piController.totalPages
                  ? () => _piController.fetchProformaInvoices(page: _piController.currentPage + 1)
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
