import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/di/service_locator.dart';
import 'package:mlf_frontend/core/utils/app_notification.dart';
import 'package:mlf_frontend/features/admin/domain/entities/godown_entity.dart';
import 'package:mlf_frontend/features/admin/presentation/controllers/godown_controller.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import '../../domain/entities/delivery_challan_entity.dart';
import '../controllers/delivery_challan_controller.dart';
import '../widgets/delivery_challan_dialog.dart';
import '../widgets/delivery_challan_detail_dialog.dart';
import '../widgets/delivery_challan_entry_dialog.dart';

class DeliveryChallanPage extends StatefulWidget {
  const DeliveryChallanPage({super.key});

  @override
  State<DeliveryChallanPage> createState() => _DeliveryChallanPageState();
}

typedef ProcessProgramPage = DeliveryChallanPage;

class _DeliveryChallanPageState extends State<DeliveryChallanPage> {
  late final DeliveryChallanController _controller;
  late final GodownController _godownController;
  late final InventoryController _inventoryController;
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _horizontalScrollController = ScrollController();
  final ScrollController _verticalScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller = sl<DeliveryChallanController>();
    _godownController = sl<GodownController>();
    _inventoryController = sl<InventoryController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _godownController.setTypeFilter(null);
      _godownController.setSearch(null);
      _controller.fetchDeliveryChallans();
      _godownController.fetchGodowns();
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
      builder: (_) => DeliveryChallanEntryDialog(
        initialProgramType: _controller.selectedType ?? ProcessProgramType.knittingProgram,
      ),
    );

    if (result == true && mounted) {
      AppNotification.showSuccess(
        context,
        _controller.successMessage ?? 'Process program created successfully!',
      );
    }
  }

  void _openEditDialog(DeliveryChallanEntity dc) async {
    if (dc.isFromStockTransfer) {
      AppNotification.showError(
        context,
        'This document was generated from Stock Transfer #${dc.stockTransferNumber.isNotEmpty ? dc.stockTransferNumber : ""}. Please edit it from the Stock Transfer tab.',
      );
      return;
    }

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => DeliveryChallanEntryDialog(challanToEdit: dc),
    );

    if (result == true && mounted) {
      AppNotification.showSuccess(
        context,
        _controller.successMessage ?? 'Process program updated successfully!',
      );
    }
  }

  void _openDetailDialog(DeliveryChallanEntity dc) {
    showDialog(
      context: context,
      builder: (_) => DeliveryChallanDetailDialog(
        challan: dc,
        onEdit: () => _openEditDialog(dc),
        onDelete: () => _confirmDelete(dc),
      ),
    );
  }

  void _openPrintDialog(DeliveryChallanEntity dc) {
    showDialog(
      context: context,
      builder: (_) => DeliveryChallanDialog(challan: dc),
    );
  }

  void _confirmDelete(DeliveryChallanEntity dc) async {
    if (dc.isFromStockTransfer) {
      AppNotification.showError(
        context,
        'This document was generated from Stock Transfer #${dc.stockTransferNumber.isNotEmpty ? dc.stockTransferNumber : ""}. Please delete the Stock Transfer instead.',
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.delete_outline, color: AppColors.error, size: 22),
            ),
            const SizedBox(width: 10),
            Text('Delete ${dc.type.label}'),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${dc.type.label} "${dc.displayDocNumber}"?\n\n'
          '${dc.isFromStockTransfer ? "Note: This is linked to Stock Transfer ${dc.stockTransferNumber}." : "Note: This does not affect stock."}',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await _controller.deleteDeliveryChallan(dc.id);
      if (mounted) {
        if (success) {
          AppNotification.showSuccess(
            context,
            _controller.successMessage ?? 'Document deleted successfully!',
          );
        } else if (_controller.errorMessage != null) {
          AppNotification.showError(
            context,
            _controller.errorMessage!,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 700;

    return AnimatedBuilder(
      animation: Listenable.merge([_controller, _godownController, _inventoryController]),
      builder: (context, _) {
        return Scaffold(
          backgroundColor: Colors.grey.shade50,
          body: Padding(
            padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(isMobile),
                const SizedBox(height: 12),
                _buildEnumTabs(),
                const SizedBox(height: 12),
                _buildFilterBar(isMobile),
                const SizedBox(height: 12),
                if (_controller.errorMessage != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.error),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _controller.errorMessage!,
                            style: const TextStyle(color: AppColors.error, fontSize: 13),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () => _controller.clearMessages(),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: _controller.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _controller.challans.isEmpty
                          ? _buildEmptyState()
                          : _buildChallansTable(isMobile),
                ),
                if (_controller.pagination.totalPages > 1) _buildPagination(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isMobile) {
    final currentTypeLabel = _controller.selectedType?.label ?? 'All Programs';

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Jobwork Program',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Jobwork Programs • $currentTypeLabel',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            ),
            onPressed: _openCreateDialog,
            icon: const Icon(Icons.add, size: 20),
            label: Text('New $currentTypeLabel', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Jobwork Program',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage Jobwork Programs • Viewing $currentTypeLabel',
                style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: _openCreateDialog,
          icon: const Icon(Icons.add, size: 20),
          label: Text('New $currentTypeLabel', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  /// Dynamic tabs derived directly from ProcessProgramType enum plus an All tab
  Widget _buildEnumTabs() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // All tab
          Expanded(
            child: InkWell(
              onTap: () => _controller.setSelectedType(null),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _controller.isAllSelected ? AppColors.primary.withValues(alpha: 0.08) : Colors.transparent,
                  border: Border(
                    bottom: BorderSide(
                      color: _controller.isAllSelected ? AppColors.primary : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.grid_view_rounded,
                      size: 18,
                      color: _controller.isAllSelected ? AppColors.primary : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'All',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: _controller.isAllSelected ? FontWeight.bold : FontWeight.w500,
                        color: _controller.isAllSelected ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Enum tabs
          ...ProcessProgramType.values.map((type) {
            final isSelected = _controller.selectedType == type;
            IconData icon;
            switch (type) {
              case ProcessProgramType.deliveryChallan:
                icon = Icons.local_shipping_outlined;
                break;
              case ProcessProgramType.knittingProgram:
                icon = Icons.precision_manufacturing_outlined;
                break;
              case ProcessProgramType.dyeingProgram:
                icon = Icons.color_lens_outlined;
                break;
            }

            return Expanded(
              child: InkWell(
                onTap: () => _controller.setSelectedType(type),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : Colors.transparent,
                    border: Border(
                      bottom: BorderSide(
                        color: isSelected ? AppColors.primary : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        icon,
                        size: 18,
                        color: isSelected ? AppColors.primary : AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        type.label,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected ? AppColors.primary : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterBar(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 10,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          // Search Box
          SizedBox(
            width: isMobile ? double.infinity : 280,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Doc #, Party, Godown...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          _controller.setSearchQuery(null);
                        },
                      )
                    : null,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (val) => _controller.setSearchQuery(val.trim().isEmpty ? null : val.trim()),
            ),
          ),

          // GST / Non-GST Filter
          SizedBox(
            width: 170,
            child: DropdownButtonFormField<bool?>(
              initialValue: _controller.isGstFilter,
              isDense: true,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Tax Filter',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(value: null, child: Text('All (GST & Non-GST)')),
                DropdownMenuItem(value: true, child: Text('GST Only')),
                DropdownMenuItem(value: false, child: Text('Non-GST Only')),
              ],
              onChanged: (val) => _controller.setGstFilter(val),
            ),
          ),

          // Godown Filter
          SizedBox(
            width: isMobile ? double.infinity : 210,
            child: DropdownButtonFormField<String?>(
              key: ValueKey(_controller.selectedItemId),
              initialValue: _controller.selectedItemId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Filter Item', isDense: true),
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('All Items')),
                ..._inventoryController.items.map((x) => DropdownMenuItem<String?>(value: x.id, child: Text(x.name, overflow: TextOverflow.ellipsis))),
              ],
              onChanged: _controller.setItemFilter,
            ),
          ),
          // Godown Filter
          Builder(
            builder: (context) {
              final Map<String, GodownEntity> uniqueGodownsMap = {};
              for (final g in _godownController.godowns) {
                if (g.id.isNotEmpty) uniqueGodownsMap[g.id] = g;
              }
              final godownList = uniqueGodownsMap.values.toList();
              final isSelectedValid = uniqueGodownsMap.containsKey(_controller.selectedGodownId);
              final activeValue = isSelectedValid ? _controller.selectedGodownId : null;

              return SizedBox(
                width: 220,
                child: DropdownButtonFormField<String?>(
                  key: ValueKey('main_godown_filter_${activeValue}_${godownList.length}'),
                  initialValue: activeValue,
                  isDense: true,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Godown Filter',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Godowns')),
                    ...godownList.map(
                      (g) => DropdownMenuItem(
                        value: g.id,
                        child: Text('${g.name} (${g.type})', overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (val) => _controller.setGodownFilter(val),
                ),
              );
            },
          ),

          // Reset button
          IconButton(
            tooltip: 'Refresh / Reset Filters',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _searchController.clear();
              _controller.clearFilters();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final typeLabel = _controller.selectedType?.label ?? 'Jobwork Program';

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _controller.selectedType == ProcessProgramType.deliveryChallan
                ? Icons.local_shipping_outlined
                : (_controller.selectedType == ProcessProgramType.dyeingProgram
                    ? Icons.color_lens_outlined
                    : Icons.precision_manufacturing_outlined),
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No $typeLabel Records Found',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a new $typeLabel entry or generate one during stock movement.',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            onPressed: _openCreateDialog,
            icon: const Icon(Icons.add, size: 18),
            label: Text('Create New $typeLabel'),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(ProcessProgramType type) {
    Color bg;
    Color fg;
    switch (type) {
      case ProcessProgramType.knittingProgram:
        bg = Colors.blue.withValues(alpha: 0.12);
        fg = Colors.blue.shade800;
        break;
      case ProcessProgramType.dyeingProgram:
        bg = Colors.deepPurple.withValues(alpha: 0.12);
        fg = Colors.deepPurple.shade800;
        break;
      case ProcessProgramType.deliveryChallan:
        bg = Colors.amber.withValues(alpha: 0.15);
        fg = Colors.brown.shade800;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        type.shortName,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildChallansTable(bool isMobile) {
    final isAll = _controller.isAllSelected;
    final isKnitting = _controller.selectedType == ProcessProgramType.knittingProgram;
    final isDyeing = _controller.selectedType == ProcessProgramType.dyeingProgram;
    final isSpecificProcess = isKnitting || isDyeing;

    String partyHeaderLabel;
    if (isKnitting) {
      partyHeaderLabel = 'Knitter / Unit';
    } else if (isDyeing) {
      partyHeaderLabel = 'Dyer / Unit';
    } else if (_controller.selectedType == ProcessProgramType.deliveryChallan) {
      partyHeaderLabel = 'Consignee (To)';
    } else {
      partyHeaderLabel = 'Party / Unit';
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Scrollbar(
        controller: _verticalScrollController,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _verticalScrollController,
          child: Scrollbar(
            controller: _horizontalScrollController,
            thumbVisibility: true,
            notificationPredicate: (_) => true,
            child: SingleChildScrollView(
              controller: _horizontalScrollController,
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 1000),
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                  dataRowMinHeight: 52,
                  dataRowMaxHeight: 64,
                  columns: [
                    DataColumn(
                      label: Text(
                        isSpecificProcess ? 'Program Number' : (isAll ? 'Doc / Program #' : 'DC Number'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (isAll)
                      const DataColumn(label: Text('Type', style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                    if (!isSpecificProcess)
                      const DataColumn(label: Text('Consignor (From)', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text(partyHeaderLabel, style: const TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(label: Text('Items', style: TextStyle(fontWeight: FontWeight.bold))),
                    if (!isSpecificProcess)
                      const DataColumn(label: Text('Total Qty', style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(label: Text('Tax Mode', style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(label: Text('Origin', style: TextStyle(fontWeight: FontWeight.bold))),
                    const DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: _controller.challans.map((dc) {
                    final localDate = dc.date.toLocal();
                    final dateStr =
                        '${localDate.day.toString().padLeft(2, '0')}/${localDate.month.toString().padLeft(2, '0')}/${localDate.year}';

                    final itemsSummary = dc.items.isNotEmpty
                        ? '${dc.items.first.itemName}${dc.items.length > 1 ? " (+${dc.items.length - 1} more)" : ""}'
                        : (dc.knittingDetails?.fabricType.isNotEmpty == true
                            ? 'Fabric: ${dc.knittingDetails!.fabricType}${dc.knittingDetails!.color.isNotEmpty ? " (${dc.knittingDetails!.color})" : ""}'
                            : '-');

                    final totalQtyFormatted =
                        dc.totalQuantity % 1 == 0 ? dc.totalQuantity.toInt().toString() : dc.totalQuantity.toStringAsFixed(2);

                    final knitterOrConsignee = dc.type.isProcessProgram
                        ? (dc.knittingDetails?.knitterName.isNotEmpty == true
                            ? dc.knittingDetails!.knitterName
                            : (dc.consignee.name.isNotEmpty ? dc.consignee.name : '-'))
                        : dc.consignee.name;

                    return DataRow(
                      cells: [
                        DataCell(
                          InkWell(
                            onTap: () => _openDetailDialog(dc),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  dc.displayDocNumber,
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (isAll)
                          DataCell(_buildTypeBadge(dc.type)),
                        DataCell(Text(dateStr, style: const TextStyle(fontSize: 13))),
                        if (!isSpecificProcess)
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(dc.consignor.name.isNotEmpty ? dc.consignor.name : '-', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                if (dc.consignor.state.isNotEmpty)
                                  Text(dc.consignor.state, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                              ],
                            ),
                          ),
                        DataCell(
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(knitterOrConsignee, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              if (dc.consignee.state.isNotEmpty && !dc.type.isProcessProgram)
                                Text(dc.consignee.state, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                            ],
                          ),
                        ),
                        DataCell(
                          Text(itemsSummary, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                        ),
                        if (!isSpecificProcess)
                          DataCell(
                            Text(totalQtyFormatted, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: dc.isGst ? Colors.blue.withValues(alpha: 0.12) : Colors.orange.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              dc.isGst ? 'GST' : 'NO GST',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: dc.isGst ? Colors.blue.shade800 : Colors.orange.shade900,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: dc.isFromStockTransfer ? Colors.teal.withValues(alpha: 0.12) : Colors.purple.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              dc.isFromStockTransfer ? 'Transfer' : 'Direct Entry',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: dc.isFromStockTransfer ? Colors.teal.shade800 : Colors.purple.shade800,
                              ),
                            ),
                          ),
                        ),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.print_outlined, color: AppColors.primary, size: 20),
                                tooltip: 'Print PDF',
                                onPressed: () => _openPrintDialog(dc),
                              ),
                              IconButton(
                                icon: const Icon(Icons.visibility_outlined, size: 20),
                                tooltip: 'View Details',
                                onPressed: () => _openDetailDialog(dc),
                              ),
                              if (!dc.isFromStockTransfer) ...[
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, size: 20),
                                  tooltip: 'Edit',
                                  onPressed: () => _openEditDialog(dc),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                  tooltip: 'Delete',
                                  onPressed: () => _confirmDelete(dc),
                                ),
                              ] else ...[
                                IconButton(
                                  icon: Icon(Icons.edit_off_outlined, size: 20, color: Colors.grey.shade400),
                                  tooltip: 'Generated from Stock Transfer (edit there)',
                                  onPressed: () {
                                    AppNotification.show(
                                      context,
                                      message: 'Linked to Stock Transfer #${dc.stockTransferNumber}. Edit or delete via Stock Transfer.',
                                    );
                                  },
                                ),
                              ],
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
    );
  }

  Widget _buildPagination() {
    final p = _controller.pagination;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Showing Page ${p.currentPage} of ${p.totalPages} (${p.totalCount} total)',
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: p.currentPage > 1
                    ? () => _controller.fetchDeliveryChallans(page: p.currentPage - 1)
                    : null,
              ),
              Text(
                '${p.currentPage} / ${p.totalPages}',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: p.currentPage < p.totalPages
                    ? () => _controller.fetchDeliveryChallans(page: p.currentPage + 1)
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
