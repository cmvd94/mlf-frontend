import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/di/service_locator.dart';
import 'package:mlf_frontend/core/utils/app_notification.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import '../../domain/entities/purchase_order_entity.dart';
import '../controllers/purchase_order_controller.dart';
import '../widgets/purchase_order_entry_dialog.dart';
import '../widgets/purchase_order_detail_dialog.dart';
import '../widgets/purchase_order_bill_dialog.dart';

class PurchaseOrderPage extends StatefulWidget {
  const PurchaseOrderPage({super.key});

  @override
  State<PurchaseOrderPage> createState() => _PurchaseOrderPageState();
}

class _PurchaseOrderPageState extends State<PurchaseOrderPage> {
  late final PurchaseOrderController _poController;
  late final InventoryController _inventoryController;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _poController = sl<PurchaseOrderController>();
    _inventoryController = sl<InventoryController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _poController.fetchPurchaseOrders();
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
      builder: (_) => PurchaseOrderEntryDialog(
        purchaseOrderController: _poController,
        inventoryController: _inventoryController,
      ),
    );

    if (result == true && mounted) {
      _poController.fetchPurchaseOrders(page: 1, reset: true);
    }
  }

  void _openEditDialog(PurchaseOrderEntity po) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PurchaseOrderEntryDialog(
        purchaseOrderController: _poController,
        inventoryController: _inventoryController,
        existingPurchaseOrder: po,
      ),
    );

    if (result == true && mounted) {
      _poController.fetchPurchaseOrders(page: _poController.currentPage);
    }
  }

  void _openDetailDialog(PurchaseOrderEntity po) {
    showDialog(
      context: context,
      builder: (_) => PurchaseOrderDetailDialog(purchaseOrder: po),
    );
  }

  void _openPrintDialog(PurchaseOrderEntity po) {
    showDialog(
      context: context,
      builder: (_) => PurchaseOrderBillDialog(purchaseOrder: po),
    );
  }

  void _confirmDelete(PurchaseOrderEntity po) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppColors.error),
            SizedBox(width: 8),
            Text('Delete Purchase Order'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete Purchase Order "${po.poNumber}"?\n\n'
          'Note: Purchase Orders do not affect actual stock.',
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
        final success = await _poController.deletePurchaseOrder(po.id);
        if (mounted) {
          if (success) {
            AppNotification.showSuccess(
              context,
              _poController.successMessage ?? 'Purchase order deleted successfully!',
            );
          } else if (_poController.errorMessage != null) {
            AppNotification.showError(context, _poController.errorMessage!);
          }
        }
      } catch (e) {
        if (mounted) {
          AppNotification.showError(context, 'Failed to delete purchase order: $e');
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    return AnimatedBuilder(
      animation: _poController,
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
                const SizedBox(height: 12),
                _buildAdvancedFilters(isMobile),
                const SizedBox(height: 16),
                if (_poController.errorMessage != null) ...[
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
                            _poController.errorMessage!,
                            style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16, color: AppColors.error),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => _poController.clearMessages(),
                        ),
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: _poController.isLoading && _poController.purchaseOrders.isEmpty
                      ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                      : _poController.purchaseOrders.isEmpty
                          ? _buildEmptyState()
                          : _buildPOTable(isMobile),
                ),
                if (_poController.purchaseOrders.isNotEmpty) ...[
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
                child: const Icon(Icons.assignment, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Purchase Order (PO)',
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
            'Order items from suppliers without altering stock inventory',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _openCreateDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('New Purchase Order', style: TextStyle(fontWeight: FontWeight.bold)),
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
              child: const Icon(Icons.assignment, color: AppColors.primary, size: 26),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Purchase Order Management (PO)',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
                Text(
                  'Manage vendor purchase orders — stock is not affected until actual Purchase entry',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
        ElevatedButton.icon(
          onPressed: _openCreateDialog,
          icon: const Icon(Icons.add, size: 20),
          label: const Text('New Purchase Order', style: TextStyle(fontWeight: FontWeight.bold)),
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
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by PO #, Party name, Notes...',
                  hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                  prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.primary),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            _searchController.clear();
                            _poController.setSearchQuery('');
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
                onSubmitted: (value) => _poController.setSearchQuery(value.trim()),
              ),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () => _poController.setSearchQuery(_searchController.text.trim()),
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
              _poController.setSearchQuery('');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAdvancedFilters(bool isMobile) {
    return AnimatedBuilder(
      animation: _inventoryController,
      builder: (context, _) {
        final purchaseTypes = _inventoryController.purchaseTypes
            .where((type) => type.isActive)
            .toList();
        final items = _inventoryController.items
            .where((item) => item.isActive)
            .toList();

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: isMobile ? 280 : 190,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('purchaseOrderType_${_poController.purchaseTypeId ?? ''}'),
                  initialValue: _poController.purchaseTypeId ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Purchase type', border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('All types')),
                    ...purchaseTypes.map((type) => DropdownMenuItem(value: type.id, child: Text(type.name, overflow: TextOverflow.ellipsis))),
                  ],
                  onChanged: (value) => _poController.applyFilters(
                    purchaseTypeId: value == null || value.isEmpty ? null : value,
                    itemId: _poController.itemId,
                    isGstBill: _poController.isGstBill,
                    startDate: _poController.startDate,
                    endDate: _poController.endDate,
                  ),
                ),
              ),
              SizedBox(
                width: isMobile ? 280 : 210,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('purchaseOrderItem_${_poController.itemId ?? ''}'),
                  initialValue: _poController.itemId ?? '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Item', border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('All items')),
                    ...items.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name, overflow: TextOverflow.ellipsis))),
                  ],
                  onChanged: (value) => _poController.applyFilters(
                    purchaseTypeId: _poController.purchaseTypeId,
                    itemId: value == null || value.isEmpty ? null : value,
                    isGstBill: _poController.isGstBill,
                    startDate: _poController.startDate,
                    endDate: _poController.endDate,
                  ),
                ),
              ),
              SizedBox(
                width: isMobile ? 280 : 160,
                child: DropdownButtonFormField<String>(
                  key: ValueKey('purchaseOrderTax_${_poController.isGstBill}'),
                  initialValue: _poController.isGstBill == null ? 'all' : _poController.isGstBill! ? 'gst' : 'non_gst',
                  decoration: const InputDecoration(labelText: 'Tax type', border: OutlineInputBorder()),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All')),
                    DropdownMenuItem(value: 'gst', child: Text('GST')),
                    DropdownMenuItem(value: 'non_gst', child: Text('Non-GST')),
                  ],
                  onChanged: (value) => _poController.applyFilters(
                    purchaseTypeId: _poController.purchaseTypeId,
                    itemId: _poController.itemId,
                    isGstBill: value == 'all' ? null : value == 'gst',
                    startDate: _poController.startDate,
                    endDate: _poController.endDate,
                  ),
                ),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.date_range),
                label: Text(_dateRangeLabel(context)),
                onPressed: _selectDateRange,
              ),
              TextButton.icon(
                onPressed: _poController.clearFilters,
                icon: const Icon(Icons.clear),
                label: const Text('Clear filters'),
              ),
            ],
          ),
        );
      },
    );
  }

  String _dateRangeLabel(BuildContext context) {
    final start = _poController.startDate;
    final end = _poController.endDate;
    if (start == null || end == null) return 'Current month';
    final localizations = MaterialLocalizations.of(context);
    return '${localizations.formatCompactDate(start)} – ${localizations.formatCompactDate(end)}';
  }

  Future<void> _selectDateRange() async {
    final start = _poController.startDate;
    final end = _poController.endDate;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDateRange: start != null && end != null
          ? DateTimeRange(start: start, end: end)
          : null,
    );
    if (!mounted || range == null) return;
    _poController.applyFilters(
      purchaseTypeId: _poController.purchaseTypeId,
      itemId: _poController.itemId,
      isGstBill: _poController.isGstBill,
      startDate: range.start,
      endDate: range.end,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            'No Purchase Orders Found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 4),
          Text(
            'Create a new Purchase Order using the button above.',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildPOTable(bool isMobile) {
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
                        DataColumn(label: Text('PO #', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Purchase Type', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Party (Supplier)', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Company Godown', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Items Summary', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Total Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('GST Status', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Net Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: _poController.purchaseOrders.map((po) {
                        final dateStr =
                            '${po.date.day.toString().padLeft(2, '0')}/${po.date.month.toString().padLeft(2, '0')}/${po.date.year}';

                        final itemsDesc = po.items
                            .map((i) => '${i.itemName} (${i.actualQuantity.toStringAsFixed(1)} ${i.perSymbol})')
                            .join(', ');

                        return DataRow(
                          cells: [
                            DataCell(
                              InkWell(
                                onTap: () => _openDetailDialog(po),
                                child: Text(
                                  po.poNumber,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ),
                            ),
                            DataCell(Text(dateStr)),
                            DataCell(Text(po.purchaseTypeName.isNotEmpty ? po.purchaseTypeName : '-')),
                            DataCell(
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(po.partyName, style: const TextStyle(fontWeight: FontWeight.w600)),
                                  if (po.partyCode.isNotEmpty)
                                    Text(po.partyCode,
                                        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            DataCell(Text(po.companyGodownName.isNotEmpty ? po.companyGodownName : '-')),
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
                                po.totalActualQuantity.toStringAsFixed(2),
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: po.isGstBill
                                      ? AppColors.primary.withValues(alpha: 0.1)
                                      : Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  po.isGstBill ? 'GST (${po.gstPercentage.toStringAsFixed(0)}%)' : 'Non-GST',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: po.isGstBill ? AppColors.primary : Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                '₹${po.totalAmount.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.visibility_outlined, size: 18, color: AppColors.primary),
                                    tooltip: 'View Details',
                                    onPressed: () => _openDetailDialog(po),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.print_outlined, size: 18, color: Colors.blueGrey),
                                    tooltip: 'Print Purchase Order',
                                    onPressed: () => _openPrintDialog(po),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined, size: 18, color: Colors.blue),
                                    tooltip: 'Edit PO',
                                    onPressed: () => _openEditDialog(po),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                                    tooltip: 'Delete PO',
                                    onPressed: () => _confirmDelete(po),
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
          'Showing page ${_poController.currentPage} of ${_poController.pagination.totalPages} (${_poController.pagination.totalCount} total)',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
        ),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: _poController.pagination.hasPreviousPage
                  ? () => _poController.previousPage()
                  : null,
            ),
            Text(
              '${_poController.currentPage}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: _poController.pagination.hasNextPage
                  ? () => _poController.nextPage()
                  : null,
            ),
          ],
        ),
      ],
    );
  }
}
