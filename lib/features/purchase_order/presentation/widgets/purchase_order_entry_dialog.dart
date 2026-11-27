import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/constants/app_constants.dart';
import 'package:mlf_frontend/core/utils/app_notification.dart';
import 'package:mlf_frontend/core/widgets/app_popup_select_field.dart';
import 'package:mlf_frontend/features/admin/domain/entities/godown_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/party_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/purchase_type_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/item_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/uom_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/per_unit_entity.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import '../../domain/entities/purchase_order_entity.dart';
import '../controllers/purchase_order_controller.dart';

class _ItemRowData {
  String? id;
  String? itemId;
  String? godownId;
  String? uomId;
  String? perId;
  final TextEditingController dcNoController;
  final TextEditingController lotNoController;
  TextEditingController get batchNoController => dcNoController;
  final TextEditingController uomQtyController;
  final TextEditingController actualQtyController;
  final TextEditingController billedQtyController;
  final TextEditingController rateController;

  _ItemRowData({
    this.id,
    this.itemId,
    this.godownId,
    this.uomId,
    this.perId,
    String dcNo = '',
    String lotNo = '',
    String batchNo = '',
    String uomQty = '1',
    String actualQty = '1',
    String billedQty = '1',
    String rate = '',
    VoidCallback? onChanged,
  })  : dcNoController = TextEditingController(text: dcNo.isNotEmpty ? dcNo : batchNo),
        lotNoController = TextEditingController(text: lotNo),
        uomQtyController = TextEditingController(text: uomQty),
        actualQtyController = TextEditingController(text: actualQty),
        billedQtyController = TextEditingController(text: billedQty),
        rateController = TextEditingController(text: rate) {
    if (onChanged != null) {
      billedQtyController.addListener(onChanged);
      rateController.addListener(onChanged);
    }
  }

  void dispose() {
    dcNoController.dispose();
    lotNoController.dispose();
    uomQtyController.dispose();
    actualQtyController.dispose();
    billedQtyController.dispose();
    rateController.dispose();
  }
}

class PurchaseOrderEntryDialog extends StatefulWidget {
  final PurchaseOrderController purchaseOrderController;
  final InventoryController inventoryController;
  final PurchaseOrderEntity? existingPurchaseOrder;

  const PurchaseOrderEntryDialog({
    super.key,
    required this.purchaseOrderController,
    required this.inventoryController,
    this.existingPurchaseOrder,
  });

  @override
  State<PurchaseOrderEntryDialog> createState() => _PurchaseOrderEntryDialogState();
}

class _PurchaseOrderEntryDialogState extends State<PurchaseOrderEntryDialog> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _selectedDate;
  String? _selectedPartyId;
  String? _selectedPurchaseTypeId;
  String? _selectedCompanyGodownId;

  late bool _isGstBill;
  late double _selectedGstPercentage;

  late final TextEditingController _notesController;
  final List<_ItemRowData> _rows = [];

  bool get isEditing => widget.existingPurchaseOrder != null;
  bool _isFullScreen = false;
  String? _formErrorMessage;

  void _showError(String message) {
    if (mounted) {
      setState(() {
        _formErrorMessage = message;
      });
      AppNotification.showError(context, message);
    }
  }

  @override
  void initState() {
    super.initState();
    final po = widget.existingPurchaseOrder;
    final initialDate = po?.date.toLocal() ?? DateTime.now();
    _selectedDate = DateTime(initialDate.year, initialDate.month, initialDate.day);
    _selectedPartyId = po?.partyId;
    _selectedPurchaseTypeId = po?.purchaseTypeId;
    _selectedCompanyGodownId = (po?.companyGodownId.isNotEmpty ?? false) ? po?.companyGodownId : null;
    _notesController = TextEditingController(text: po?.notes ?? '');

    _isGstBill = po?.isGstBill ?? false;
    _selectedGstPercentage = (po != null && po.gstPercentage > 0)
        ? po.gstPercentage
        : AppConstants.defaultGstPercentage;

    if (po != null && po.items.isNotEmpty) {
      for (final it in po.items) {
        _rows.add(_ItemRowData(
          id: it.id,
          itemId: it.itemId,
          godownId: it.godownId,
          dcNo: it.dcNo,
          lotNo: it.lotNo,
          batchNo: it.batchNo,
          uomId: it.uomId,
          perId: it.perId,
          uomQty: it.uomQuantity.toString(),
          actualQty: it.actualQuantity.toString(),
          billedQty: it.billedQuantity.toString(),
          rate: it.rate.toString(),
          onChanged: () => setState(() {}),
        ));
      }
    } else {
      _rows.add(_ItemRowData(onChanged: () => setState(() {})));
    }

    widget.inventoryController.fetchMasters();
  }

  @override
  void dispose() {
    _notesController.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addRow() {
    setState(() {
      _rows.add(_ItemRowData(onChanged: () => setState(() {})));
    });
  }

  void _removeRow(int index) {
    if (_rows.length <= 1) return;
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _onItemChanged(int index, String? itemId) {
    setState(() {
      final row = _rows[index];
      row.itemId = itemId;
      if (itemId != null) {
        final item = widget.inventoryController.items
            .where((it) => it.id == itemId)
            .firstOrNull;
        if (item != null) {
          row.uomId = item.defaultUomId;
          row.perId = item.defaultPerId;
          if (item.standardRate > 0 && row.rateController.text.isEmpty) {
            row.rateController.text = item.standardRate.toString();
          }
        }
      }
    });
  }

  double _calculateSubtotal(List<dynamic> perUnits) {
    double sum = 0.0;
    for (final row in _rows) {
      final billed = double.tryParse(row.billedQtyController.text.trim()) ?? 0.0;
      final rate = double.tryParse(row.rateController.text.trim()) ?? 0.0;
      double multiplier = 1.0;
      if (row.perId != null) {
        final p = perUnits.where((pu) => pu.id == row.perId).firstOrNull;
        if (p != null && p.multiplier > 0) {
          multiplier = p.multiplier.toDouble();
        }
      }
      sum += (billed * rate) / multiplier;
    }
    return sum;
  }

  double _calculateTotalAmount(List<dynamic> perUnits) {
    final sub = _calculateSubtotal(perUnits);
    if (!_isGstBill) return sub;
    final gst = sub * (_selectedGstPercentage / 100);
    return sub + gst;
  }

  Future<void> _submit() async {
    setState(() => _formErrorMessage = null);

    try {
      if (!_formKey.currentState!.validate()) return;

      if (_selectedPartyId == null || _selectedPartyId!.isEmpty) {
        _showError('Please select a Party Name from master');
        return;
      }
      if (_selectedPurchaseTypeId == null || _selectedPurchaseTypeId!.isEmpty) {
        _showError('Please select a Purchase Type from master');
        return;
      }
      if (_selectedCompanyGodownId == null || _selectedCompanyGodownId!.isEmpty) {
        _showError('Please select a Company Godown for this Purchase Order');
        return;
      }

      for (int i = 0; i < _rows.length; i++) {
        final row = _rows[i];
        if (row.itemId == null || row.itemId!.isEmpty) {
          _showError('Row ${i + 1}: Please select an Item');
          return;
        }
        if (row.godownId == null || row.godownId!.isEmpty) {
          _showError('Row ${i + 1}: Please select a Godown');
          return;
        }
        if (row.uomId == null || row.uomId!.isEmpty) {
          _showError('Row ${i + 1}: Please select a Unit of Measurement (UOM)');
          return;
        }
        if (row.perId == null || row.perId!.isEmpty) {
          _showError('Row ${i + 1}: Please select a Per Unit');
          return;
        }
      }

      final items = _rows.map((r) {
        final uomQty = double.tryParse(r.uomQtyController.text.trim()) ?? 1.0;
        final actualQty = double.tryParse(r.actualQtyController.text.trim()) ?? 1.0;
        final billedQty = double.tryParse(r.billedQtyController.text.trim()) ?? 1.0;
        final rate = double.tryParse(r.rateController.text.trim()) ?? 0.0;

        return PurchaseOrderItemInput(
          id: r.id,
          itemId: r.itemId!,
          godownId: r.godownId!,
          companyGodownId: _selectedCompanyGodownId,
          dcNo: r.dcNoController.text.trim(),
          lotNo: r.lotNoController.text.trim(),
          batchNo: r.batchNoController.text.trim(),
          uomId: r.uomId!,
          uomQuantity: uomQty,
          actualQuantity: actualQty,
          billedQuantity: billedQty,
          rate: rate,
          perId: r.perId!,
        );
      }).toList();

      bool success;
      if (isEditing) {
        success = await widget.purchaseOrderController.updatePurchaseOrder(
          id: widget.existingPurchaseOrder!.id,
          date: _selectedDate,
          partyId: _selectedPartyId!,
          purchaseTypeId: _selectedPurchaseTypeId!,
          companyGodownId: _selectedCompanyGodownId!,
          items: items,
          isGstBill: _isGstBill,
          gstPercentage: _isGstBill ? _selectedGstPercentage : 0.0,
          notes: _notesController.text.trim(),
        );
      } else {
        success = await widget.purchaseOrderController.createPurchaseOrder(
          date: _selectedDate,
          partyId: _selectedPartyId!,
          purchaseTypeId: _selectedPurchaseTypeId!,
          companyGodownId: _selectedCompanyGodownId!,
          items: items,
          isGstBill: _isGstBill,
          gstPercentage: _isGstBill ? _selectedGstPercentage : 0.0,
          notes: _notesController.text.trim(),
        );
      }

      if (success && mounted) {
        AppNotification.showSuccess(
          context,
          widget.purchaseOrderController.successMessage ??
              (isEditing ? 'Purchase Order updated successfully' : 'Purchase Order created successfully'),
        );
        Navigator.pop(context, true);
      } else if (mounted && widget.purchaseOrderController.errorMessage != null) {
        _showError(widget.purchaseOrderController.errorMessage!);
      }
    } catch (e) {
      _showError('Operation failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final inv = widget.inventoryController;
    final List<PartyEntity> parties = inv.parties.where((p) => p.isActive).toList();
    final List<PurchaseTypeEntity> purchaseTypes = inv.purchaseTypes.where((t) => t.isActive).toList();
    final List<GodownEntity> allGodowns = inv.godowns.where((g) => g.isActive).toList();
    final List<GodownEntity> companyGodowns = allGodowns.where((g) => g.type == GodownType.companyGodown).toList();
    final List<ItemEntity> items = inv.items.where((i) => i.isActive).toList();
    final List<UomEntity> uoms = inv.uoms.where((u) => u.isActive).toList();
    final List<PerUnitEntity> perUnits = inv.perUnits.where((p) => p.isActive).toList();

    if (companyGodowns.length == 1) {
      _selectedCompanyGodownId ??= companyGodowns.first.id;
    }

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    final subtotal = _calculateSubtotal(perUnits);
    final totalAmount = _calculateTotalAmount(perUnits);

    return Dialog(
      insetPadding: _isFullScreen
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(
              horizontal: isMobile ? 8 : 24,
              vertical: isMobile ? 8 : 24,
            ),
      shape: _isFullScreen ? const RoundedRectangleBorder() : RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _isFullScreen ? double.infinity : 1100,
          maxHeight: _isFullScreen ? double.infinity : 820,
        ),
        child: Padding(
          padding: EdgeInsets.all(isMobile ? 12 : 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(isMobile),
                const Divider(height: 20),
                if (_formErrorMessage != null) ...[
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _formErrorMessage!,
                            style: const TextStyle(color: AppColors.error, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, size: 16, color: AppColors.error),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => setState(() => _formErrorMessage = null),
                        ),
                      ],
                    ),
                  ),
                ],
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildFormHeaderCard(isMobile, parties, purchaseTypes, companyGodowns),
                        const SizedBox(height: 16),
                        _buildItemsSection(isMobile, items, allGodowns, uoms, perUnits),
                        const SizedBox(height: 16),
                        _buildNotesAndSummary(isMobile, subtotal, totalAmount),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 20),
                _buildActions(totalAmount),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Row(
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
                isEditing
                    ? 'Edit Purchase Order (${widget.existingPurchaseOrder?.poNumber})'
                    : 'New Purchase Order (PO)',
                style: TextStyle(
                  fontSize: isMobile ? 16 : 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              const Text(
                'Create or modify purchase orders — does not alter stock inventory',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        IconButton(
          icon: Icon(_isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen),
          tooltip: _isFullScreen ? 'Exit Full Screen' : 'Full Screen',
          onPressed: () => setState(() => _isFullScreen = !_isFullScreen),
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildFormHeaderCard(
    bool isMobile,
    List<PartyEntity> parties,
    List<PurchaseTypeEntity> purchaseTypes,
    List<GodownEntity> companyGodowns,
  ) {
    final dateStr =
        '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';

    return Card(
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
              'Order & Party Information',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : 200,
                  child: InkWell(
                    onTap: _selectDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date *',
                        prefixIcon: Icon(Icons.calendar_today, size: 18),
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      ),
                      child: Text(dateStr, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 260,
                  child: AppPopupSelectField<String>(
                    key: ValueKey('po_party_$_selectedPartyId'),
                    value: _selectedPartyId,
                    labelText: 'Party (Supplier) *',
                    hintText: 'Select Party',
                    title: 'Select Supplier / Party',
                    headerIcon: Icons.person_pin,
                    prefixIcon: const Icon(Icons.person, size: 18),
                    items: parties.map((p) => AppPopupOption<String>(
                      value: p.id,
                      label: p.name,
                      subtitle: p.partyCode.isNotEmpty ? 'Code: ${p.partyCode}' : null,
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedPartyId = val),
                    validator: (val) => val == null || val.isEmpty ? 'Party is required' : null,
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 220,
                  child: AppPopupSelectField<String>(
                    key: ValueKey('po_type_$_selectedPurchaseTypeId'),
                    value: _selectedPurchaseTypeId,
                    labelText: 'Purchase Type *',
                    hintText: 'Select Type',
                    title: 'Select Purchase Type',
                    headerIcon: Icons.category,
                    prefixIcon: const Icon(Icons.category, size: 18),
                    items: purchaseTypes.map((pt) => AppPopupOption<String>(
                      value: pt.id,
                      label: pt.name,
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedPurchaseTypeId = val),
                    validator: (val) => val == null || val.isEmpty ? 'Type is required' : null,
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : 240,
                  child: AppPopupSelectField<String>(
                    key: ValueKey('po_cgodown_$_selectedCompanyGodownId'),
                    value: _selectedCompanyGodownId,
                    labelText: 'Company Godown *',
                    hintText: 'Select Company Godown',
                    title: 'Select Company Godown',
                    headerIcon: Icons.business,
                    prefixIcon: const Icon(Icons.warehouse, size: 18),
                    items: companyGodowns.map((g) => AppPopupOption<String>(
                      value: g.id,
                      label: g.name,
                      subtitle: g.godownId.isNotEmpty ? 'Code: ${g.godownId}' : null,
                    )).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedCompanyGodownId = val;
                        for (final r in _rows) {
                          if (r.godownId == null) {
                            r.godownId = val;
                          }
                        }
                      });
                    },
                    validator: (val) => val == null || val.isEmpty ? 'Company Godown is required' : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection(
    bool isMobile,
    List<ItemEntity> items,
    List<GodownEntity> allGodowns,
    List<UomEntity> uoms,
    List<PerUnitEntity> perUnits,
  ) {
    return Card(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order Items (${_rows.length})',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
                ElevatedButton.icon(
                  onPressed: _addRow,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Add Item Row'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...List.generate(_rows.length, (index) {
              return _buildItemRow(index, isMobile, items, allGodowns, uoms, perUnits);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildItemRow(
    int index,
    bool isMobile,
    List<ItemEntity> items,
    List<GodownEntity> allGodowns,
    List<UomEntity> uoms,
    List<PerUnitEntity> perUnits,
  ) {
    final row = _rows[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.primary,
                child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 11)),
              ),
              const SizedBox(width: 8),
              Text('Item #${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const Spacer(),
              if (_rows.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 18),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Remove Row',
                  onPressed: () => _removeRow(index),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              SizedBox(
                width: isMobile ? double.infinity : 220,
                child: AppPopupSelectField<String>(
                  key: ValueKey('po_item_${index}_${row.itemId}'),
                  value: row.itemId,
                  labelText: 'Item *',
                  hintText: 'Select Item',
                  title: 'Select Item',
                  items: items.map((it) => AppPopupOption<String>(
                    value: it.id,
                    label: it.name,
                    subtitle: it.itemCode.isNotEmpty ? 'Code: ${it.itemCode}' : null,
                  )).toList(),
                  onChanged: (val) => _onItemChanged(index, val),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 180,
                child: AppPopupSelectField<String>(
                  key: ValueKey('po_godown_${index}_${row.godownId}'),
                  value: row.godownId ?? _selectedCompanyGodownId,
                  labelText: 'Godown *',
                  hintText: 'Select Godown',
                  title: 'Select Item Godown',
                  items: allGodowns.map((g) => AppPopupOption<String>(
                    value: g.id,
                    label: g.name,
                  )).toList(),
                  onChanged: (val) => setState(() => row.godownId = val),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 120,
                child: TextFormField(
                  controller: row.dcNoController,
                  decoration: const InputDecoration(
                    labelText: 'DC #',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 120,
                child: TextFormField(
                  controller: row.lotNoController,
                  decoration: const InputDecoration(
                    labelText: 'Lot #',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 100,
                child: TextFormField(
                  controller: row.actualQtyController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Actual Qty *',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 100,
                child: TextFormField(
                  controller: row.billedQtyController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Billed Qty *',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 120,
                child: AppPopupSelectField<String>(
                  key: ValueKey('po_uom_${index}_${row.uomId}'),
                  value: row.uomId,
                  labelText: 'UOM *',
                  hintText: 'Select UOM',
                  title: 'Select Unit of Measure',
                  items: uoms.map((u) => AppPopupOption<String>(
                    value: u.id,
                    label: u.name,
                    subtitle: u.symbol,
                  )).toList(),
                  onChanged: (val) => setState(() => row.uomId = val),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 110,
                child: TextFormField(
                  controller: row.rateController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Rate (₹) *',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  ),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
              ),
              SizedBox(
                width: isMobile ? double.infinity : 120,
                child: AppPopupSelectField<String>(
                  key: ValueKey('po_per_${index}_${row.perId}'),
                  value: row.perId,
                  labelText: 'Per Unit *',
                  hintText: 'Select Per',
                  title: 'Select Pricing Unit (Per)',
                  items: perUnits.map((pu) => AppPopupOption<String>(
                    value: pu.id,
                    label: pu.name,
                    subtitle: pu.symbol,
                  )).toList(),
                  onChanged: (val) => setState(() => row.perId = val),
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotesAndSummary(bool isMobile, double subtotal, double totalAmount) {
    return Card(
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
            Row(
              children: [
                Checkbox(
                  value: _isGstBill,
                  activeColor: AppColors.primary,
                  onChanged: (val) => setState(() => _isGstBill = val ?? false),
                ),
                const Text('GST Bill', style: TextStyle(fontWeight: FontWeight.bold)),
                if (_isGstBill) ...[
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 120,
                    child: DropdownButtonFormField<double>(
                      value: _selectedGstPercentage,
                      decoration: const InputDecoration(
                        labelText: 'GST %',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      ),
                      items: const [
                        DropdownMenuItem(value: 0.0, child: Text('0%')),
                        DropdownMenuItem(value: 5.0, child: Text('5%')),
                        DropdownMenuItem(value: 12.0, child: Text('12%')),
                        DropdownMenuItem(value: 18.0, child: Text('18%')),
                        DropdownMenuItem(value: 28.0, child: Text('28%')),
                      ],
                      onChanged: (val) => setState(() => _selectedGstPercentage = val ?? 18.0),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(
                labelText: 'Notes / Remarks',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Subtotal: ₹${subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (_isGstBill)
                    Text(
                      'GST (${_selectedGstPercentage.toStringAsFixed(0)}%): ₹${(subtotal * (_selectedGstPercentage / 100)).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary),
                    ),
                  Text(
                    'Net Total: ₹${totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(double totalAmount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: widget.purchaseOrderController.isSaving ? null : _submit,
          child: widget.purchaseOrderController.isSaving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : Text(isEditing ? 'Update Purchase Order' : 'Save Purchase Order'),
        ),
      ],
    );
  }
}
