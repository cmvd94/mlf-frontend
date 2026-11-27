import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/constants/app_constants.dart';
import 'package:mlf_frontend/core/di/service_locator.dart';
import 'package:mlf_frontend/core/utils/app_notification.dart';
import 'package:mlf_frontend/core/widgets/app_popup_select_field.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import 'package:mlf_frontend/features/stock_transfer/domain/entities/available_stock_entity.dart';
import '../../domain/entities/proforma_invoice_entity.dart';
import '../controllers/proforma_invoice_controller.dart';

class _PIItemRowData {
  String? godownStockId;
  String? itemId;
  String? godownId;
  String? uomId;
  String? perId;
  String hsnCode = '';
  double maxAvailableStock = 0.0;

  final TextEditingController lotNoController;
  final TextEditingController uomQtyController;
  final TextEditingController actualQtyController;
  final TextEditingController billedQtyController;
  final TextEditingController rateController;

  _PIItemRowData({
    this.godownStockId,
    this.itemId,
    this.godownId,
    this.uomId,
    this.perId,
    this.hsnCode = '',
    this.maxAvailableStock = 0.0,
    String lotNo = '',
    String uomQty = '1',
    String actualQty = '1',
    String billedQty = '1',
    String rate = '',
    VoidCallback? onChanged,
  })  : lotNoController = TextEditingController(text: lotNo),
        uomQtyController = TextEditingController(text: uomQty),
        actualQtyController = TextEditingController(text: actualQty),
        billedQtyController = TextEditingController(text: billedQty),
        rateController = TextEditingController(text: rate) {
    if (onChanged != null) {
      actualQtyController.addListener(onChanged);
      billedQtyController.addListener(onChanged);
      rateController.addListener(onChanged);
    }
  }

  double get uomQuantity => double.tryParse(uomQtyController.text.trim()) ?? 1.0;
  double get actualQuantity => double.tryParse(actualQtyController.text.trim()) ?? 0.0;
  double get billedQuantity => double.tryParse(billedQtyController.text.trim()) ?? actualQuantity;
  double get rate => double.tryParse(rateController.text.trim()) ?? 0.0;

  void dispose() {
    lotNoController.dispose();
    uomQtyController.dispose();
    actualQtyController.dispose();
    billedQtyController.dispose();
    rateController.dispose();
  }
}

class ProformaInvoiceEntryDialog extends StatefulWidget {
  final ProformaInvoiceEntity? proformaInvoiceToEdit;

  const ProformaInvoiceEntryDialog({super.key, this.proformaInvoiceToEdit});

  @override
  State<ProformaInvoiceEntryDialog> createState() => _ProformaInvoiceEntryDialogState();
}

class _ProformaInvoiceEntryDialogState extends State<ProformaInvoiceEntryDialog> {
  late final ProformaInvoiceController _piController;
  late final InventoryController _inventoryController;

  final _formKey = GlobalKey<FormState>();

  bool get _isEditMode => widget.proformaInvoiceToEdit != null;

  late DateTime _selectedDate;
  String? _selectedSalesTypeId;
  String? _selectedPartyId;
  late final TextEditingController _invoiceNoController;
  late final TextEditingController _dcNoController;

  bool _isGstBill = false;
  double _selectedGstPercentage = AppConstants.defaultGstPercentage;

  late final TextEditingController _notesController;
  final List<_PIItemRowData> _rows = [];

  bool _isInit = true;
  bool _isFullScreen = false;
  String? _formErrorMessage;

  static const List<double> _gstOptions = [0, 5, 12, 18, 28];

  @override
  void initState() {
    super.initState();
    _piController = sl<ProformaInvoiceController>();
    _inventoryController = sl<InventoryController>();

    final p = widget.proformaInvoiceToEdit;
    final initialDate = p?.date.toLocal() ?? DateTime.now();
    _selectedDate = DateTime(initialDate.year, initialDate.month, initialDate.day);
    _selectedSalesTypeId = p?.salesTypeId.isNotEmpty ?? false ? p?.salesTypeId : null;
    _selectedPartyId = p?.partyId.isNotEmpty ?? false ? p?.partyId : null;
    _invoiceNoController = TextEditingController(text: p?.invoiceNo ?? '');
    _dcNoController = TextEditingController(text: p?.dcNo ?? '');
    _notesController = TextEditingController(text: p?.notes.isNotEmpty ?? false ? p!.notes : (p?.narration ?? ''));

    _isGstBill = p?.isGstBill ?? false;
    _selectedGstPercentage = (p != null && p.gstPercentage > 0)
        ? p.gstPercentage
        : AppConstants.defaultGstPercentage;

    if (p != null && p.items.isNotEmpty) {
      for (final it in p.items) {
        _rows.add(_PIItemRowData(
          godownStockId: it.godownStockId,
          itemId: it.itemId,
          godownId: it.godownId,
          uomId: it.uomId,
          perId: it.perId,
          hsnCode: it.hsnCode,
          lotNo: it.lotNo,
          uomQty: it.uomQuantity.toString(),
          actualQty: it.actualQuantity.toString(),
          billedQty: it.billedQuantity.toString(),
          rate: it.rate.toString(),
          maxAvailableStock: it.actualQuantity,
          onChanged: () => setState(() {}),
        ));
      }
    } else {
      _rows.add(_PIItemRowData(onChanged: () => setState(() {})));
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    if (!_isInit) return;
    _isInit = false;

    await Future.wait([
      _inventoryController.fetchMasters(),
      _piController.fetchAvailableStocks(
        proformaInvoiceId: widget.proformaInvoiceToEdit?.id,
      ),
    ]);

    if (mounted && _selectedSalesTypeId == null && _inventoryController.salesTypes.isNotEmpty) {
      setState(() {
        _selectedSalesTypeId = _inventoryController.salesTypes.first.id;
      });
    }
  }

  @override
  void dispose() {
    _invoiceNoController.dispose();
    _dcNoController.dispose();
    _notesController.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _addRow() {
    setState(() {
      _rows.add(_PIItemRowData(onChanged: () => setState(() {})));
    });
  }

  void _removeRow(int index) {
    if (_rows.length <= 1) {
      AppNotification.showError(context, 'At least one line item is required for proforma invoice');
      return;
    }
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
    });
  }

  void _onStockSelected(int index, AvailableStockEntity stock) {
    final row = _rows[index];
    setState(() {
      row.godownStockId = stock.godownStockId;
      row.itemId = stock.itemId;
      row.godownId = stock.godownId;
      row.uomId = stock.uomId;
      row.perId = stock.perId;
      row.maxAvailableStock = stock.currentStock;
      row.lotNoController.text = stock.lotNo;
      row.rateController.text = stock.rate.toStringAsFixed(2);
      if (row.actualQtyController.text.isEmpty || row.actualQtyController.text == '0') {
        row.actualQtyController.text = '1';
        row.billedQtyController.text = '1';
      }
    });
  }

  double get _subTotal {
    double total = 0.0;
    for (final row in _rows) {
      final billedQty = row.billedQuantity;
      final rate = row.rate;

      double multiplier = 1.0;
      if (row.perId != null && row.perId!.isNotEmpty) {
        final per = _inventoryController.perUnits.where((p) => p.id == row.perId).firstOrNull;
        if (per != null && per.multiplier > 0) {
          multiplier = per.multiplier.toDouble();
        }
      }

      total += (billedQty * rate) / multiplier;
    }
    return total;
  }

  double get _gstAmount => _isGstBill ? (_subTotal * _selectedGstPercentage) / 100 : 0.0;
  double get _totalAmount => _subTotal + _gstAmount;

  Future<void> _submitForm() async {
    setState(() => _formErrorMessage = null);

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedSalesTypeId == null || _selectedSalesTypeId!.isEmpty) {
      setState(() => _formErrorMessage = 'Sales Type is required');
      return;
    }

    if (_selectedPartyId == null || _selectedPartyId!.isEmpty) {
      setState(() => _formErrorMessage = 'Party (Customer) is required');
      return;
    }

    if (_rows.isEmpty) {
      setState(() => _formErrorMessage = 'At least one item is required');
      return;
    }

    final List<ProformaInvoiceItemInput> itemInputs = [];
    for (int i = 0; i < _rows.length; i++) {
      final r = _rows[i];
      if ((r.godownStockId == null || r.godownStockId!.isEmpty) && (r.itemId == null || r.itemId!.isEmpty)) {
        setState(() => _formErrorMessage = 'Row ${i + 1}: Select an Item or Stock Batch');
        return;
      }
      if (r.actualQuantity <= 0) {
        setState(() => _formErrorMessage = 'Row ${i + 1}: Actual quantity must be > 0');
        return;
      }
      if (r.rate < 0) {
        setState(() => _formErrorMessage = 'Row ${i + 1}: Rate cannot be negative');
        return;
      }

      itemInputs.add(ProformaInvoiceItemInput(
        godownStockId: r.godownStockId,
        itemId: r.itemId,
        godownId: r.godownId,
        dcNo: _dcNoController.text.trim(),
        lotNo: r.lotNoController.text.trim(),
        hsnCode: r.hsnCode,
        uomId: r.uomId,
        uomQuantity: r.uomQuantity,
        actualQuantity: r.actualQuantity,
        billedQuantity: r.billedQuantity,
        rate: r.rate,
        perId: r.perId,
      ));
    }

    bool success;
    if (_isEditMode) {
      success = await _piController.updateProformaInvoice(
        widget.proformaInvoiceToEdit!.id,
        date: _selectedDate,
        salesTypeId: _selectedSalesTypeId,
        partyId: _selectedPartyId,
        invoiceNo: _invoiceNoController.text.trim(),
        dcNo: _dcNoController.text.trim(),
        items: itemInputs,
        isGstBill: _isGstBill,
        gstPercentage: _selectedGstPercentage,
        notes: _notesController.text.trim(),
        narration: _notesController.text.trim(),
      );
    } else {
      success = await _piController.createProformaInvoice(
        date: _selectedDate,
        salesTypeId: _selectedSalesTypeId!,
        partyId: _selectedPartyId!,
        invoiceNo: _invoiceNoController.text.trim(),
        dcNo: _dcNoController.text.trim(),
        items: itemInputs,
        isGstBill: _isGstBill,
        gstPercentage: _selectedGstPercentage,
        notes: _notesController.text.trim(),
        narration: _notesController.text.trim(),
      );
    }

    if (mounted) {
      if (success) {
        AppNotification.showSuccess(
          context,
          _piController.successMessage ?? (_isEditMode ? 'Proforma Invoice updated!' : 'Proforma Invoice created!'),
        );
        Navigator.pop(context, true);
      } else if (_piController.errorMessage != null) {
        setState(() => _formErrorMessage = _piController.errorMessage);
        AppNotification.showError(context, _piController.errorMessage!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 800;

    final dialogWidth = _isFullScreen ? screenWidth : (isMobile ? screenWidth * 0.96 : screenWidth * 0.88).clamp(340.0, 1180.0);
    final dialogHeight = _isFullScreen ? screenHeight : (isMobile ? screenHeight * 0.94 : screenHeight * 0.90);

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: _isFullScreen ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_isFullScreen ? 0 : 12)),
      child: Container(
        width: dialogWidth,
        height: dialogHeight,
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              if (_formErrorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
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
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderFields(isMobile),
                      const SizedBox(height: 16),
                      _buildItemsSection(isMobile),
                      const SizedBox(height: 16),
                      _buildTotalsAndGstSection(isMobile),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.description_outlined, color: Colors.blue, size: 22),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditMode ? 'Edit Proforma Invoice (${widget.proformaInvoiceToEdit!.proformaInvoiceNumber})' : 'New Proforma Invoice Entry (PI)',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                ),
                const Text(
                  'Quotation & proforma billing without stock deduction',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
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
        ),
      ],
    );
  }

  Widget _buildHeaderFields(bool isMobile) {
    final partyItems = _inventoryController.parties
        .where((p) => p.isActive)
        .map((p) => AppPopupOption<String>(
              value: p.id,
              label: p.name,
              subtitle: p.address.isNotEmpty ? p.address : null,
            ))
        .toList();

    final salesTypeItems = _inventoryController.salesTypes
        .where((s) => s.isActive)
        .map((s) => AppPopupOption<String>(
              value: s.id,
              label: s.name,
              subtitle: s.code.isNotEmpty ? s.code : null,
            ))
        .toList();

    return Card(
      elevation: 0,
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 14,
          runSpacing: 12,
          children: [
            // Date picker
            SizedBox(
              width: isMobile ? double.infinity : 180,
              child: InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _selectedDate = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date *',
                    prefixIcon: Icon(Icons.calendar_today, size: 18),
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  ),
                  child: Text(
                    '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),

            // Sales Type
            SizedBox(
              width: isMobile ? double.infinity : 200,
              child: AppPopupSelectField<String>(
                labelText: 'Sales Type *',
                hintText: 'Select Sales Type',
                prefixIcon: const Icon(Icons.category_outlined, size: 20),
                value: _selectedSalesTypeId,
                items: salesTypeItems,
                onChanged: (val) => setState(() => _selectedSalesTypeId = val),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
            ),

            // Party (Customer)
            SizedBox(
              width: isMobile ? double.infinity : 280,
              child: AppPopupSelectField<String>(
                labelText: 'Party (Buyer/Customer) *',
                hintText: 'Select Customer',
                prefixIcon: const Icon(Icons.person_outline, size: 20),
                value: _selectedPartyId,
                items: partyItems,
                onChanged: (val) => setState(() => _selectedPartyId = val),
                validator: (val) => val == null || val.isEmpty ? 'Party is required' : null,
              ),
            ),

            // Custom Invoice No
            SizedBox(
              width: isMobile ? double.infinity : 180,
              child: TextFormField(
                controller: _invoiceNoController,
                decoration: const InputDecoration(
                  labelText: 'Invoice # / Ref',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
              ),
            ),

            // Common DC No
            SizedBox(
              width: isMobile ? double.infinity : 180,
              child: TextFormField(
                controller: _dcNoController,
                decoration: const InputDecoration(
                  labelText: 'DC Number',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsSection(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Item Lines',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primaryDark),
            ),
            ElevatedButton.icon(
              onPressed: _addRow,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Line'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ..._rows.asMap().entries.map((entry) => _buildItemRow(entry.key, entry.value, isMobile)),
      ],
    );
  }

  Widget _buildItemRow(int index, _PIItemRowData row, bool isMobile) {
    final stockItems = _piController.availableStocks
        .map((s) => AppPopupOption<AvailableStockEntity>(
              value: s,
              label: '${s.itemName} • ${s.godownName}',
              subtitle: 'Lot: ${s.lotNo.isNotEmpty ? s.lotNo : "N/A"} | DC: ${s.dcNo.isNotEmpty ? s.dcNo : "N/A"} | Avail: ${s.currentStock} ${s.perSymbol}',
            ))
        .toList();

    final itemMasters = _inventoryController.items
        .where((i) => i.isActive)
        .map((i) => AppPopupOption<String>(
              value: i.id,
              label: i.name,
              subtitle: i.itemCode,
            ))
        .toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Line Number
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary),
                  ),
                ),

                // Select from available stock batches OR master item
                SizedBox(
                  width: isMobile ? double.infinity : 280,
                  child: AppPopupSelectField<AvailableStockEntity>(
                    labelText: 'Available Stock Batch',
                    hintText: 'Select from Godown Stock',
                    prefixIcon: const Icon(Icons.inventory_2_outlined, size: 20),
                    value: _piController.availableStocks.where((s) => s.godownStockId == row.godownStockId).firstOrNull,
                    items: stockItems,
                    onChanged: (stock) {
                      if (stock != null) {
                        _onStockSelected(index, stock);
                      }
                    },
                  ),
                ),

                // Or fallback item master
                if (row.godownStockId == null)
                  SizedBox(
                    width: isMobile ? double.infinity : 200,
                    child: AppPopupSelectField<String>(
                      labelText: 'Master Item',
                      hintText: 'Select Item',
                      prefixIcon: const Icon(Icons.style_outlined, size: 20),
                      value: row.itemId,
                      items: itemMasters,
                      onChanged: (itId) {
                        setState(() {
                          row.itemId = itId;
                          final it = _inventoryController.items.where((i) => i.id == itId).firstOrNull;
                          if (it != null) {
                            row.uomId = it.defaultUomId;
                            row.perId = it.defaultPerId;
                            if (it.standardRate > 0) {
                              row.rateController.text = it.standardRate.toStringAsFixed(2);
                            }
                          }
                        });
                      },
                    ),
                  ),

                // Lot No
                SizedBox(
                  width: 110,
                  child: TextFormField(
                    controller: row.lotNoController,
                    decoration: const InputDecoration(
                      labelText: 'Lot #',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                  ),
                ),

                // Actual Qty
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: row.actualQtyController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Actual Qty *',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                    onChanged: (val) {
                      if (row.billedQtyController.text.isEmpty || row.billedQtyController.text == '0') {
                        row.billedQtyController.text = val;
                      }
                      setState(() {});
                    },
                  ),
                ),

                // Billed Qty
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: row.billedQtyController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Billed Qty *',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                  ),
                ),

                // Rate
                SizedBox(
                  width: 100,
                  child: TextFormField(
                    controller: row.rateController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Rate *',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                  ),
                ),

                // Line Amount (Calculated)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '₹ ${((row.billedQuantity * row.rate)).toStringAsFixed(2)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),

                // Remove Button
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                  tooltip: 'Remove Row',
                  onPressed: () => _removeRow(index),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalsAndGstSection(bool isMobile) {
    return Card(
      elevation: 0,
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Checkbox(
                  value: _isGstBill,
                  onChanged: (val) => setState(() => _isGstBill = val ?? false),
                ),
                const Text('Enable GST Calculation', style: TextStyle(fontWeight: FontWeight.bold)),
                if (_isGstBill) ...[
                  const SizedBox(width: 16),
                  const Text('GST Rate:'),
                  const SizedBox(width: 8),
                  DropdownButton<double>(
                    value: _selectedGstPercentage,
                    items: _gstOptions.map((g) => DropdownMenuItem(value: g, child: Text('$g %'))).toList(),
                    onChanged: (val) => setState(() => _selectedGstPercentage = val ?? 18.0),
                  ),
                ],
              ],
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes / Quotation Terms',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Sub Total: ₹ ${_subTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 14)),
                    if (_isGstBill)
                      Text('GST (${_selectedGstPercentage.toStringAsFixed(0)}%): ₹ ${_gstAmount.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text(
                      'Grand Total: ₹ ${_totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 12),
        ElevatedButton.icon(
          onPressed: _piController.isSaving ? null : _submitForm,
          icon: _piController.isSaving
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.check, size: 18),
          label: Text(_piController.isSaving ? 'Saving...' : (_isEditMode ? 'Update PI' : 'Save PI')),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }
}
