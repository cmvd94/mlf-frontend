import 'package:flutter/material.dart';
import 'package:mlf_frontend/core/constants/app_colors.dart';
import 'package:mlf_frontend/core/di/service_locator.dart';
import 'package:mlf_frontend/core/utils/app_notification.dart';
import 'package:mlf_frontend/features/admin/domain/entities/godown_entity.dart';
import 'package:mlf_frontend/features/admin/presentation/controllers/godown_controller.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/item_entity.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import '../../domain/entities/delivery_challan_entity.dart';
import '../../domain/repositories/delivery_challan_repository.dart';
import '../controllers/delivery_challan_controller.dart';

class DeliveryChallanEntryDialog extends StatefulWidget {
  final DeliveryChallanEntity? challanToEdit;
  final ProcessProgramType? initialProgramType;

  const DeliveryChallanEntryDialog({
    super.key,
    this.challanToEdit,
    this.initialProgramType,
  });

  @override
  State<DeliveryChallanEntryDialog> createState() => _DeliveryChallanEntryDialogState();
}

class _DeliveryChallanItemRow {
  ItemEntity? selectedItem;
  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController hsnCodeController = TextEditingController();
  final TextEditingController uomQtyController = TextEditingController();
  final TextEditingController qtyController = TextEditingController();
  final TextEditingController rateController = TextEditingController();
  String? uomId;
  String? perId;

  void dispose() {
    itemNameController.dispose();
    hsnCodeController.dispose();
    uomQtyController.dispose();
    qtyController.dispose();
    rateController.dispose();
  }
}

class _KnittingSettingRow {
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController diaController = TextEditingController();
  final TextEditingController gaugeController = TextEditingController();
  final TextEditingController loopLengthController = TextEditingController();
  final TextEditingController valueController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();

  void dispose() {
    descriptionController.dispose();
    diaController.dispose();
    gaugeController.dispose();
    loopLengthController.dispose();
    valueController.dispose();
    remarksController.dispose();
  }
}

class _DeliveryChallanEntryDialogState extends State<DeliveryChallanEntryDialog> {
  late final DeliveryChallanController _challanController;
  late final InventoryController _inventoryController;
  late final GodownController _godownController;

  bool get _isEditMode => widget.challanToEdit != null;

  ProcessProgramType _programType = ProcessProgramType.deliveryChallan;
  DateTime _selectedDate = DateTime.now();
  bool _isGst = false;
  final TextEditingController _dcNoController = TextEditingController();
  final TextEditingController _vehicleNoController = TextEditingController();
  final TextEditingController _narrationController = TextEditingController();

  // Consignor & Consignee godowns (for Delivery Challan)
  String? _consignorGodownId;
  String? _consigneeGodownId;

  // Mandatory Company Godown
  String? _companyGodownId;

  // Knitting Details (for Knitting Program)
  String? _knittingGodownId;
  final TextEditingController _knitterNameController = TextEditingController();
  final TextEditingController _knitterAddressController = TextEditingController();
  final TextEditingController _knitterPhoneController = TextEditingController();
  final TextEditingController _knitterGstinController = TextEditingController();
  final TextEditingController _orderNoController = TextEditingController();
  final TextEditingController _fabricTypeController = TextEditingController();
  final TextEditingController _colorController = TextEditingController();
  final List<_KnittingSettingRow> _knittingSettingRows = [];

  final List<_DeliveryChallanItemRow> _itemRows = [];
  bool _isFullScreen = false;
  String? _formErrorMessage;

  List<GodownEntity> get _allGodowns {
    final Map<String, GodownEntity> map = {};
    for (final g in _godownController.godowns) {
      if (g.isActive) map[g.id] = g;
    }
    for (final g in _inventoryController.godowns) {
      if (g.isActive) map[g.id] = g;
    }

    // Preserve existing godowns from edit mode even if inactive or not yet in paginated list
    if (_isEditMode && widget.challanToEdit != null) {
      final edit = widget.challanToEdit!;
      if (edit.companyGodownId.isNotEmpty && !map.containsKey(edit.companyGodownId)) {
        final cgName = edit.companyGodown?.name.isNotEmpty == true
            ? edit.companyGodown!.name
            : 'Company Godown (${edit.companyGodownId})';
        map[edit.companyGodownId] = GodownEntity(
          id: edit.companyGodownId,
          godownId: edit.companyGodownId,
          name: cgName,
          type: GodownType.companyGodown,
          country: '',
          zone: '',
          state: '',
          district: '',
          pincode: '',
          address: edit.companyGodown?.address ?? '',
          gstin: edit.companyGodown?.gstin ?? '',
          phoneNumber: edit.companyGodown?.phoneNumber ?? '',
          supervisors: const [],
          assistants: const [],
          isActive: true,
          isDeleted: false,
        );
      }
      if (edit.knittingDetails != null && edit.knittingDetails!.godownId.isNotEmpty) {
        final gid = edit.knittingDetails!.godownId;
        if (!map.containsKey(gid)) {
          final knitterName = edit.knittingDetails!.knitterName.isNotEmpty
              ? edit.knittingDetails!.knitterName
              : 'Unit ($gid)';
          map[gid] = GodownEntity(
            id: gid,
            godownId: gid,
            name: knitterName,
            type: GodownType.jobworkGodown,
            country: '',
            zone: '',
            state: '',
            district: '',
            pincode: '',
            address: edit.knittingDetails!.address,
            gstin: edit.knittingDetails!.gstin,
            phoneNumber: edit.knittingDetails!.phone,
            supervisors: const [],
            assistants: const [],
            isActive: true,
            isDeleted: false,
          );
        }
      }
      if (edit.consignor.godownId.isNotEmpty && !map.containsKey(edit.consignor.godownId)) {
        map[edit.consignor.godownId] = GodownEntity(
          id: edit.consignor.godownId,
          godownId: edit.consignor.godownId,
          name: edit.consignor.name.isNotEmpty ? edit.consignor.name : 'Consignor (${edit.consignor.godownId})',
          type: GodownType.companyGodown,
          country: '',
          zone: '',
          state: '',
          district: '',
          pincode: '',
          address: edit.consignor.address,
          gstin: edit.consignor.gstin,
          phoneNumber: edit.consignor.phone,
          supervisors: const [],
          assistants: const [],
          isActive: true,
          isDeleted: false,
        );
      }
      if (edit.consignee.godownId.isNotEmpty && !map.containsKey(edit.consignee.godownId)) {
        map[edit.consignee.godownId] = GodownEntity(
          id: edit.consignee.godownId,
          godownId: edit.consignee.godownId,
          name: edit.consignee.name.isNotEmpty ? edit.consignee.name : 'Consignee (${edit.consignee.godownId})',
          type: GodownType.jobworkGodown,
          country: '',
          zone: '',
          state: '',
          district: '',
          pincode: '',
          address: edit.consignee.address,
          gstin: edit.consignee.gstin,
          phoneNumber: edit.consignee.phone,
          supervisors: const [],
          assistants: const [],
          isActive: true,
          isDeleted: false,
        );
      }
    }

    return map.values.toList();
  }

  List<GodownEntity> get _companyGodowns =>
      _allGodowns.where((g) => g.type == GodownType.companyGodown).toList();

  GodownEntity? get _selectedConsignorGodown =>
      _allGodowns.where((g) => g.id == _consignorGodownId).firstOrNull;

  GodownEntity? get _selectedConsigneeGodown =>
      _allGodowns.where((g) => g.id == _consigneeGodownId).firstOrNull;

  GodownEntity? get _selectedKnittingGodown =>
      _allGodowns.where((g) => g.id == _knittingGodownId).firstOrNull;

  @override
  void initState() {
    super.initState();
    _challanController = sl<DeliveryChallanController>();
    _inventoryController = sl<InventoryController>();
    _godownController = sl<GodownController>();

    if (_isEditMode) {
      final edit = widget.challanToEdit!;
      _programType = edit.type;
      _companyGodownId = edit.companyGodownId.isNotEmpty ? edit.companyGodownId : null;
      _selectedDate = edit.date;
      _isGst = edit.isGst;
      _dcNoController.text = edit.dcNumber;
      _vehicleNoController.text = edit.vehicleNo;
      _narrationController.text = edit.narration;

      _consignorGodownId = edit.consignor.godownId.isNotEmpty ? edit.consignor.godownId : null;
      _consigneeGodownId = edit.consignee.godownId.isNotEmpty ? edit.consignee.godownId : null;

      if (edit.knittingDetails != null) {
        final kd = edit.knittingDetails!;
        _knittingGodownId = kd.godownId.isNotEmpty ? kd.godownId : null;
        _knitterNameController.text = kd.knitterName;
        _knitterAddressController.text = kd.address;
        _knitterPhoneController.text = kd.phone;
        _knitterGstinController.text = kd.gstin;
        _orderNoController.text = kd.orderNo;
        _fabricTypeController.text = kd.fabricType;
        _colorController.text = kd.color;
      } else if (edit.consignee.name.isNotEmpty) {
        _knitterNameController.text = edit.consignee.name;
        _knitterAddressController.text = edit.consignee.address;
        _knitterPhoneController.text = edit.consignee.phone;
        _knitterGstinController.text = edit.consignee.gstin;
      }

      for (final st in edit.knittingSettings) {
        final row = _KnittingSettingRow();
        row.descriptionController.text = st.description;
        row.diaController.text = st.dia;
        row.gaugeController.text = st.gauge;
        row.loopLengthController.text = st.loopLength;
        row.valueController.text = st.value;
        row.remarksController.text = st.remarks;
        _knittingSettingRows.add(row);
      }

      for (final it in edit.items) {
        final row = _DeliveryChallanItemRow();
        row.itemNameController.text = it.itemName;
        row.hsnCodeController.text = it.hsnCode;
        row.uomId = it.uomId.isNotEmpty ? it.uomId : null;
        row.perId = it.perId.isNotEmpty ? it.perId : null;
        row.uomQtyController.text = it.uomQuantity > 0 ? (it.uomQuantity % 1 == 0 ? it.uomQuantity.toInt().toString() : it.uomQuantity.toString()) : '';
        row.qtyController.text = it.quantity % 1 == 0 ? it.quantity.toInt().toString() : it.quantity.toString();
        row.rateController.text = it.rate > 0 ? it.rate.toString() : '';
        _itemRows.add(row);
      }
    } else {
      _programType = widget.initialProgramType ?? _challanController.selectedType ?? ProcessProgramType.knittingProgram;
      _itemRows.add(_DeliveryChallanItemRow());
      if (_programType.isProcessProgram) {
        _knittingSettingRows.add(_KnittingSettingRow());
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    await Future.wait([
      _inventoryController.fetchMasters(),
      _godownController.fetchGodowns(),
    ]);

    // If new and godowns available, default companyGodown to first active company godown
    if (!_isEditMode && _companyGodownId == null && _companyGodowns.isNotEmpty) {
      final firstCompany = _companyGodowns.firstWhere(
        (g) => g.isActive,
        orElse: () => _companyGodowns.first,
      );
      _companyGodownId = firstCompany.id;
    }

    // If new DC and godowns available, default consignor to first godown
    if (!_isEditMode && _allGodowns.isNotEmpty && _consignorGodownId == null) {
      final firstGodown = _allGodowns.firstWhere((g) => g.isActive, orElse: () => _allGodowns.first);
      _consignorGodownId = firstGodown.id;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _dcNoController.dispose();
    _vehicleNoController.dispose();
    _narrationController.dispose();
    _knitterNameController.dispose();
    _knitterAddressController.dispose();
    _knitterPhoneController.dispose();
    _knitterGstinController.dispose();
    _orderNoController.dispose();
    _fabricTypeController.dispose();
    _colorController.dispose();
    for (final r in _knittingSettingRows) {
      r.dispose();
    }
    for (final r in _itemRows) {
      r.dispose();
    }
    super.dispose();
  }

  void _onKnittingGodownSelected(String? godownId) {
    setState(() {
      _knittingGodownId = godownId;
      if (godownId != null) {
        final g = _allGodowns.where((godown) => godown.id == godownId).firstOrNull;
        if (g != null) {
          _knitterNameController.text = g.name;
          _knitterAddressController.text = g.address;
          _knitterPhoneController.text = g.phoneNumber;
          _knitterGstinController.text = g.gstin;
        }
      }
    });
  }

  void _addKnittingSettingRow() {
    setState(() {
      _knittingSettingRows.add(_KnittingSettingRow());
    });
  }

  void _removeKnittingSettingRow(int index) {
    setState(() {
      _knittingSettingRows[index].dispose();
      _knittingSettingRows.removeAt(index);
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  void _addItemRow() {
    setState(() {
      _itemRows.add(_DeliveryChallanItemRow());
    });
  }

  void _removeItemRow(int index) {
    if (_itemRows.length <= 1) return;
    setState(() {
      _itemRows[index].dispose();
      _itemRows.removeAt(index);
    });
  }

  void _onItemSelected(int index, ItemEntity? item) {
    setState(() {
      _itemRows[index].selectedItem = item;
      if (item != null) {
        _itemRows[index].itemNameController.text = item.name;
        _itemRows[index].hsnCodeController.text = item.hsnCode;
        _itemRows[index].uomId = item.defaultUomId.isNotEmpty ? item.defaultUomId : null;
        _itemRows[index].perId = item.defaultPerId.isNotEmpty ? item.defaultPerId : null;
        if (item.standardRate > 0) {
          _itemRows[index].rateController.text = item.standardRate.toString();
        }
      }
    });
  }

  Future<void> _submit() async {
    setState(() => _formErrorMessage = null);

    if (_companyGodownId == null || _companyGodownId!.trim().isEmpty) {
      _showError('Please select Company Godown');
      return;
    }

    final bool isProcess = _programType.isProcessProgram;

    if (!isProcess) {
      if (_consignorGodownId == null || _consignorGodownId!.isEmpty) {
        _showError('Please select Consignor (Godown)');
        return;
      }
      if (_consigneeGodownId == null || _consigneeGodownId!.isEmpty) {
        _showError('Please select Consignee (Godown)');
        return;
      }
      if (_itemRows.isEmpty) {
        _showError('At least one item is required');
        return;
      }
    } else {
      final unitName = _knitterNameController.text.trim().isNotEmpty
          ? _knitterNameController.text.trim()
          : (_selectedKnittingGodown?.name ?? '');
      if (unitName.isEmpty) {
        _showError('Please select a ${_programType.partyNameLabel} godown or enter ${_programType.partyNameLabel} Name');
        return;
      }
    }

    CreateDeliveryChallanPartyInfoInput? consignorInput;
    CreateDeliveryChallanPartyInfoInput? consigneeInput;
    CreateKnittingDetailsInput? knittingDetailsInput;
    List<CreateKnittingSettingLineInput>? knittingSettingsInput;

    if (isProcess) {
      final defaultUnitName = _programType == ProcessProgramType.dyeingProgram ? 'Dyeing Unit' : 'Knitting Unit';
      final knitterName = _knitterNameController.text.trim().isNotEmpty
          ? _knitterNameController.text.trim()
          : (_selectedKnittingGodown?.name ?? defaultUnitName);
      final knitterAddress = _knitterAddressController.text.trim().isNotEmpty
          ? _knitterAddressController.text.trim()
          : _selectedKnittingGodown?.address;
      final knitterPhone = _knitterPhoneController.text.trim().isNotEmpty
          ? _knitterPhoneController.text.trim()
          : _selectedKnittingGodown?.phoneNumber;
      final knitterGstin = _knitterGstinController.text.trim().isNotEmpty
          ? _knitterGstinController.text.trim()
          : _selectedKnittingGodown?.gstin;

      knittingDetailsInput = CreateKnittingDetailsInput(
        godownId: _knittingGodownId,
        knitterName: knitterName,
        address: knitterAddress,
        phone: knitterPhone,
        gstin: knitterGstin,
        orderNo: _orderNoController.text.trim(),
        fabricType: _fabricTypeController.text.trim(),
        color: _colorController.text.trim(),
      );

      knittingSettingsInput = _knittingSettingRows
          .map((r) => CreateKnittingSettingLineInput(
                description: r.descriptionController.text.trim(),
                dia: r.diaController.text.trim(),
                gauge: _programType.requiresGauge ? r.gaugeController.text.trim() : '',
                loopLength: r.loopLengthController.text.trim(),
                value: r.valueController.text.trim(),
                remarks: r.remarksController.text.trim(),
              ))
          .where((s) =>
              (s.description != null && s.description!.isNotEmpty) ||
              (s.dia != null && s.dia!.isNotEmpty) ||
              (s.gauge != null && s.gauge!.isNotEmpty) ||
              (s.loopLength != null && s.loopLength!.isNotEmpty) ||
              (s.value != null && s.value!.isNotEmpty) ||
              (s.remarks != null && s.remarks!.isNotEmpty))
          .toList();

      consignorInput = const CreateDeliveryChallanPartyInfoInput(
        name: 'M L FABRIC',
        address: '22/24 ELANGO NAGAR,3RD CROSS STREET,S.V.COLONY\nTirupur -641604',
        state: 'TAMILNADU',
        gstin: '33AYQPV9246H2ZN',
        phone: '9626298790',
      );
      consigneeInput = CreateDeliveryChallanPartyInfoInput(
        godownId: _knittingGodownId,
        name: knitterName,
        address: knitterAddress,
        phone: knitterPhone,
        gstin: knitterGstin,
        state: 'TAMILNADU',
      );
    } else {
      final consignorGodown = _selectedConsignorGodown;
      final consigneeGodown = _selectedConsigneeGodown;

      consignorInput = CreateDeliveryChallanPartyInfoInput(
        godownId: _consignorGodownId,
        name: consignorGodown?.name ?? 'Consignor',
        address: consignorGodown?.address ?? '',
        state: consignorGodown?.state.isNotEmpty == true ? consignorGodown!.state : 'TAMILNADU',
        gstin: consignorGodown?.gstin ?? '',
        phone: consignorGodown?.phoneNumber ?? '',
      );

      consigneeInput = CreateDeliveryChallanPartyInfoInput(
        godownId: _consigneeGodownId,
        name: consigneeGodown?.name ?? 'Consignee',
        address: consigneeGodown?.address ?? '',
        state: consigneeGodown?.state.isNotEmpty == true ? consigneeGodown!.state : 'TAMILNADU',
        gstin: consigneeGodown?.gstin ?? '',
        phone: consigneeGodown?.phoneNumber ?? '',
      );
    }

    final itemsInput = <CreateDeliveryChallanItemInput>[];
    if (!isProcess) {
      for (int i = 0; i < _itemRows.length; i++) {
        final r = _itemRows[i];
        final name = r.itemNameController.text.trim();
        if (name.isEmpty) {
          _showError('Item description for row ${i + 1} is required');
          return;
        }
        final qty = double.tryParse(r.qtyController.text.trim()) ?? 0.0;
        if (qty <= 0) {
          _showError('Quantity for row ${i + 1} must be greater than zero');
          return;
        }

        final uomQty = double.tryParse(r.uomQtyController.text.trim());
        final rate = double.tryParse(r.rateController.text.trim());

        String uomSymbol = '';
        if (r.uomId != null) {
          final uom = _inventoryController.uoms.where((u) => u.id == r.uomId);
          if (uom.isNotEmpty) uomSymbol = uom.first.symbol;
        }

        String perSymbol = '';
        if (r.perId != null) {
          final per = _inventoryController.perUnits.where((p) => p.id == r.perId);
          if (per.isNotEmpty) perSymbol = per.first.symbol;
        }

        itemsInput.add(CreateDeliveryChallanItemInput(
          itemId: r.selectedItem?.id,
          itemName: name,
          hsnCode: r.hsnCodeController.text.trim(),
          uomId: r.uomId,
          uomSymbol: uomSymbol,
          uomQuantity: uomQty,
          quantity: qty,
          rate: rate,
          perId: r.perId,
          perSymbol: perSymbol,
          amount: (rate != null && rate > 0) ? qty * rate : null,
        ));
      }
    }

    final bool success;
    final docNum = _dcNoController.text.trim().isNotEmpty ? _dcNoController.text.trim() : null;

    if (_isEditMode) {
      success = await _challanController.updateDeliveryChallan(
        id: widget.challanToEdit!.id,
        type: _programType,
        companyGodownId: _companyGodownId,
        programNumber: docNum,
        dcNumber: docNum,
        date: _selectedDate,
        isGst: _isGst,
        consignor: consignorInput,
        consignee: consigneeInput,
        items: itemsInput,
        knittingDetails: knittingDetailsInput,
        knittingSettings: knittingSettingsInput,
        vehicleNo: _vehicleNoController.text.trim(),
        narration: _narrationController.text.trim(),
      );
    } else {
      success = await _challanController.createDeliveryChallan(
        type: _programType,
        companyGodownId: _companyGodownId,
        programNumber: docNum,
        dcNumber: docNum,
        date: _selectedDate,
        isGst: _isGst,
        consignor: consignorInput,
        consignee: consigneeInput,
        items: itemsInput,
        knittingDetails: knittingDetailsInput,
        knittingSettings: knittingSettingsInput,
        vehicleNo: _vehicleNoController.text.trim(),
        narration: _narrationController.text.trim(),
      );
    }

    if (success && mounted) {
      Navigator.pop(context, true);
    } else if (mounted && _challanController.errorMessage != null) {
      _showError(_challanController.errorMessage!);
    }
  }

  void _showError(String message) {
    if (mounted) {
      setState(() => _formErrorMessage = message);
      AppNotification.showError(context, message);
    }
  }

  Widget _buildGodownInfoCard(GodownEntity g) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                g.name,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: g.type == GodownType.companyGodown ? Colors.blue.shade50 : Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(
                    color: g.type == GodownType.companyGodown ? Colors.blue.shade200 : Colors.orange.shade200,
                  ),
                ),
                child: Text(
                  g.type == GodownType.companyGodown ? 'Company' : 'Jobwork',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: g.type == GodownType.companyGodown ? Colors.blue.shade800 : Colors.orange.shade800,
                  ),
                ),
              ),
            ],
          ),
          if (g.address.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(g.address, style: const TextStyle(fontSize: 11, color: Colors.black54)),
          ],
          const SizedBox(height: 3),
          Wrap(
            spacing: 12,
            children: [
              Text('State: ${g.state.isNotEmpty ? g.state : "TAMILNADU"}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
              if (g.gstin.isNotEmpty) Text('GSTIN: ${g.gstin}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.black87)),
              if (g.phoneNumber.isNotEmpty) Text('Phone: ${g.phoneNumber}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKnittingDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.indigo.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  _programType == ProcessProgramType.dyeingProgram
                      ? Icons.color_lens_outlined
                      : Icons.precision_manufacturing_outlined,
                  size: 18,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _programType.partySectionTitle,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.indigo),
              ),
              const Spacer(),
              if (_selectedKnittingGodown != null)
                Text(
                  'Auto-filled from ${_selectedKnittingGodown!.name}',
                  style: TextStyle(fontSize: 11, color: Colors.indigo.shade700, fontStyle: FontStyle.italic),
                ),
            ],
          ),
          const SizedBox(height: 12),
          // Row 1: Select Unit/Godown + Party Name + Phone + GSTIN
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Builder(
                  builder: (context) {
                    final isKnittingValid = _allGodowns.any((g) => g.id == _knittingGodownId);
                    final activeKnittingId = isKnittingValid ? _knittingGodownId : null;
                    return DropdownButtonFormField<String?>(
                      key: ValueKey('knitting_godown_${activeKnittingId}_${_allGodowns.length}'),
                      initialValue: activeKnittingId,
                      isExpanded: true,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: 'Select ${_programType.partyNameLabel} / Godown',
                        hintText: 'Choose to auto-fill details',
                        border: const OutlineInputBorder(),
                        isDense: true,
                        prefixIcon: const Icon(Icons.warehouse_outlined, size: 20),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Custom / None', style: TextStyle(fontSize: 13))),
                        ..._allGodowns.map((g) {
                          final type = g.type == GodownType.companyGodown ? 'Company' : 'Jobwork';
                          return DropdownMenuItem(
                            value: g.id,
                            child: Text('${g.name} ($type)', style: const TextStyle(fontSize: 13)),
                          );
                        }),
                      ],
                      onChanged: _onKnittingGodownSelected,
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _knitterNameController,
                  decoration: InputDecoration(
                    labelText: '${_programType.partyNameLabel} *',
                    hintText: _programType == ProcessProgramType.dyeingProgram ? 'e.g. Sri Krishna Dyeing' : 'e.g. Shiva Murugan Knits',
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _knitterPhoneController,
                  decoration: const InputDecoration(
                    labelText: 'Phone',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _knitterGstinController,
                  decoration: const InputDecoration(
                    labelText: 'GSTIN',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Row 2: Address + Order No + Fabric Type + Color
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _knitterAddressController,
                  decoration: InputDecoration(
                    labelText: 'Unit Address',
                    hintText: '${_programType.shortName} unit address...',
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: _orderNoController,
                  decoration: const InputDecoration(
                    labelText: 'Order / Ref No',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: _fabricTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Fabric Type',
                    hintText: 'e.g. Single Jersey',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: _colorController,
                  decoration: const InputDecoration(
                    labelText: 'Color',
                    hintText: 'e.g. Navy Blue',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKnittingSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _programType.settingsTitle,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Line'),
              onPressed: _addKnittingSettingRow,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_knittingSettingRows.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.indigo.shade200, style: BorderStyle.solid),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.indigo.shade700),
                const SizedBox(width: 8),
                Text(
                  'No setting details added yet. Click "+ Add Line" to add machine or program settings.',
                  style: TextStyle(fontSize: 12, color: Colors.indigo.shade800),
                ),
              ],
            ),
          )
        else
          ...List.generate(_knittingSettingRows.length, (idx) {
            final row = _knittingSettingRows[idx];
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.indigo.shade100),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: Colors.indigo.shade100,
                    child: Text(
                      '${idx + 1}',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.indigo.shade900),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: row.descriptionController,
                      keyboardType: TextInputType.multiline,
                      minLines: 1,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Setting / Description',
                        hintText: 'e.g. Body / Collar / Rib',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      controller: row.diaController,
                      decoration: const InputDecoration(
                        labelText: 'Dia',
                        hintText: '30"',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  if (_programType.requiresGauge) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 1,
                      child: TextField(
                        controller: row.gaugeController,
                        decoration: const InputDecoration(
                          labelText: 'Gauge',
                          hintText: '24G',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: row.loopLengthController,
                      decoration: const InputDecoration(
                        labelText: 'Loop Length',
                        hintText: '2.85',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: row.valueController,
                      decoration: const InputDecoration(
                        labelText: 'Value / Wt',
                        hintText: 'e.g. 160 GSM',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: row.remarksController,
                      decoration: const InputDecoration(
                        labelText: 'Remarks',
                        hintText: 'Tension, Lycra, etc.',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                    tooltip: 'Remove Line',
                    onPressed: () => _removeKnittingSettingRow(idx),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1000;
    final isMobile = MediaQuery.of(context).size.width < 768;
    final formattedDate =
        '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';

    return Dialog(
      insetPadding: _isFullScreen
          ? EdgeInsets.zero
          : EdgeInsets.symmetric(
              horizontal: isMobile ? 8 : 24,
              vertical: isMobile ? 8 : 24,
            ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_isFullScreen ? 0 : 12),
      ),
      child: Container(
        width: _isFullScreen ? double.infinity : (isDesktop ? 1100 : double.infinity),
        height: _isFullScreen ? double.infinity : null,
        constraints: BoxConstraints(
          maxHeight: _isFullScreen ? double.infinity : MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          children: [
            // Top Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Colors.black12)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.local_shipping_outlined, color: AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isEditMode
                          ? 'Edit ${_programType.label} (Manual)'
                          : 'New ${_programType.label} (No Stock Impact)',
                      style: TextStyle(
                        fontSize: isMobile ? 15 : 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: Icon(_isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen),
                    tooltip: _isFullScreen ? 'Exit Full Screen' : 'Full Screen',
                    onPressed: () => setState(() => _isFullScreen = !_isFullScreen),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Form Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_formErrorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.error),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.error_outline, color: AppColors.error, size: 20),
                            const SizedBox(width: 8),
                            Expanded(child: Text(_formErrorMessage!, style: const TextStyle(color: AppColors.error, fontSize: 13))),
                          ],
                        ),
                      ),
                    ],

                    // Strip: Type, Date, Doc No, GST
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Dynamic Type Selector
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Type: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(width: 6),
                              ...ProcessProgramType.values.map((t) {
                                final isSel = _programType == t;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6.0),
                                  child: ChoiceChip(
                                    label: Text(t.label),
                                    selected: isSel,
                                    visualDensity: VisualDensity.compact,
                                    selectedColor: AppColors.primary.withValues(alpha: 0.15),
                                    labelStyle: TextStyle(
                                      color: isSel ? AppColors.primary : AppColors.textPrimary,
                                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                      fontSize: 12,
                                    ),
                                    onSelected: (selected) {
                                      if (selected) setState(() => _programType = t);
                                    },
                                  ),
                                );
                              }),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Date: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              Text(formattedDate, style: const TextStyle(fontSize: 13)),
                              const SizedBox(width: 8),
                              TextButton(
                                onPressed: _selectDate,
                                child: const Text('Change Date'),
                              ),
                            ],
                          ),
                          SizedBox(
                            width: 170,
                            child: TextField(
                              controller: _dcNoController,
                              decoration: InputDecoration(
                                labelText: '${_programType == ProcessProgramType.knittingProgram ? "Program #" : "DC No"} (Optional)',
                                hintText: 'Auto if blank',
                                isDense: true,
                                border: const OutlineInputBorder(),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _isGst = !_isGst),
                            borderRadius: BorderRadius.circular(4),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: _isGst,
                                  activeColor: AppColors.primary,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  onChanged: (val) => setState(() => _isGst = val ?? false),
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  '${_programType.label} (GST)',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryDark),
                                ),
                              ],
                            ),
                          ),

                          // Mandatory Company Godown Selector
                          SizedBox(
                            width: 250,
                            child: Builder(
                              builder: (context) {
                                final isCompanyValid = _companyGodowns.any((g) => g.id == _companyGodownId);
                                final activeCompanyId = isCompanyValid ? _companyGodownId : null;
                                return DropdownButtonFormField<String?>(
                                  key: ValueKey('company_godown_${activeCompanyId}_${_companyGodowns.length}'),
                                  initialValue: activeCompanyId,
                                  isDense: true,
                                  isExpanded: true,
                                  decoration: InputDecoration(
                                    labelText: 'Company Godown *',
                                    border: const OutlineInputBorder(),
                                    isDense: true,
                                    prefixIcon: const Icon(Icons.business_outlined, size: 18),
                                    helperText: widget.challanToEdit?.isFromStockTransfer == true
                                        ? 'From Stock Transfer'
                                        : null,
                                  ),
                                  items: [
                                    const DropdownMenuItem(value: null, child: Text('Select Company Godown *', style: TextStyle(fontSize: 13))),
                                    ..._companyGodowns.map(
                                      (g) => DropdownMenuItem(
                                        value: g.id,
                                        child: Text(g.name, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                                      ),
                                    ),
                                  ],
                                  onChanged: widget.challanToEdit?.isFromStockTransfer == true
                                      ? null
                                      : (val) => setState(() => _companyGodownId = val),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Consignor & Consignee Row (For Delivery Challan) OR Process Details (For Knitting / Dyeing Program)
                    if (_programType.isProcessProgram)
                      _buildKnittingDetailsCard()
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Consignor Box
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text('Consignor / Dispatch From', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blue)),
                                  const SizedBox(height: 8),
                                  Builder(
                                    builder: (context) {
                                      final isConsignorValid = _allGodowns.any((g) => g.id == _consignorGodownId);
                                      final activeConsignorId = isConsignorValid ? _consignorGodownId : null;
                                      return DropdownButtonFormField<String?>(
                                        key: ValueKey('consignor_godown_${activeConsignorId}_${_allGodowns.length}'),
                                        initialValue: activeConsignorId,
                                        isExpanded: true,
                                        isDense: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Select Consignor (Godown) *',
                                          border: OutlineInputBorder(),
                                          isDense: true,
                                          prefixIcon: Icon(Icons.warehouse_outlined, size: 20),
                                        ),
                                        items: [
                                          const DropdownMenuItem(value: null, child: Text('Select Consignor', style: TextStyle(fontSize: 13))),
                                          ..._allGodowns.map((g) {
                                            final type = g.type == GodownType.companyGodown ? 'Company' : 'Jobwork';
                                            return DropdownMenuItem(
                                              value: g.id,
                                              child: Text('${g.name} ($type)', style: const TextStyle(fontSize: 13)),
                                            );
                                          }),
                                        ],
                                        onChanged: (val) => setState(() => _consignorGodownId = val),
                                      );
                                    },
                                  ),
                                  if (_selectedConsignorGodown != null) ...[
                                    const SizedBox(height: 10),
                                    _buildGodownInfoCard(_selectedConsignorGodown!),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Consignee Box
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text('Consignee / Deliver To', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.green)),
                                  const SizedBox(height: 8),
                                  Builder(
                                    builder: (context) {
                                      final isConsigneeValid = _allGodowns.any((g) => g.id == _consigneeGodownId);
                                      final activeConsigneeId = isConsigneeValid ? _consigneeGodownId : null;
                                      return DropdownButtonFormField<String?>(
                                        key: ValueKey('consignee_godown_${activeConsigneeId}_${_allGodowns.length}'),
                                        initialValue: activeConsigneeId,
                                        isExpanded: true,
                                        isDense: true,
                                        decoration: const InputDecoration(
                                          labelText: 'Select Consignee (Godown) *',
                                          border: OutlineInputBorder(),
                                          isDense: true,
                                          prefixIcon: Icon(Icons.warehouse_outlined, size: 20),
                                        ),
                                        items: [
                                          const DropdownMenuItem(value: null, child: Text('Select Consignee', style: TextStyle(fontSize: 13))),
                                          ..._allGodowns.map((g) {
                                            final type = g.type == GodownType.companyGodown ? 'Company' : 'Jobwork';
                                            return DropdownMenuItem(
                                              value: g.id,
                                              child: Text('${g.name} ($type)', style: const TextStyle(fontSize: 13)),
                                            );
                                          }),
                                        ],
                                        onChanged: (val) => setState(() => _consigneeGodownId = val),
                                      );
                                    },
                                  ),
                                  if (_selectedConsigneeGodown != null) ...[
                                    const SizedBox(height: 10),
                                    _buildGodownInfoCard(_selectedConsigneeGodown!),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 16),

                    // Goods / Items (For Delivery Challan only)
                    if (!_programType.isProcessProgram) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Goods / Items', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add Item Row'),
                            onPressed: _addItemRow,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      // Items Table / Rows
                      ...List.generate(_itemRows.length, (idx) {
                        final r = _itemRows[idx];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: AppColors.primary.withOpacity(0.15),
                                child: Text('${idx + 1}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                              ),
                              const SizedBox(width: 8),
                              // Quick item selector
                              Expanded(
                                flex: 3,
                                child: Column(
                                  children: [
                                    Builder(
                                      builder: (context) {
                                        final isItemValid = _inventoryController.items.contains(r.selectedItem);
                                        final activeItem = isItemValid ? r.selectedItem : null;
                                        return DropdownButtonFormField<ItemEntity?>(
                                          key: ValueKey('item_selector_${idx}_${activeItem?.id}_${_inventoryController.items.length}'),
                                          initialValue: activeItem,
                                          isExpanded: true,
                                          isDense: true,
                                          decoration: const InputDecoration(labelText: 'Select Item', isDense: true, border: OutlineInputBorder()),
                                          items: [
                                            const DropdownMenuItem(value: null, child: Text('Custom Description', style: TextStyle(fontSize: 12))),
                                            ..._inventoryController.items.map(
                                              (it) => DropdownMenuItem(value: it, child: Text(it.name, style: const TextStyle(fontSize: 12))),
                                            ),
                                          ],
                                          onChanged: (it) => _onItemSelected(idx, it),
                                        );
                                      },
                                    ),
                                    const SizedBox(height: 6),
                                    TextField(
                                      controller: r.itemNameController,
                                      decoration: const InputDecoration(labelText: 'Description of Goods *', isDense: true, border: OutlineInputBorder()),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // HSN
                              Expanded(
                                flex: 1,
                                child: TextField(
                                  controller: r.hsnCodeController,
                                  decoration: const InputDecoration(labelText: 'HSN/SAC', isDense: true, border: OutlineInputBorder()),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // UOM then UOM Qty (as requested: "after hsn need uom then uom quantity")
                              Expanded(
                                flex: 2,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Builder(
                                        builder: (context) {
                                          final isUomValid = _inventoryController.uoms.any((u) => u.id == r.uomId);
                                          final activeUomId = isUomValid ? r.uomId : null;
                                          return DropdownButtonFormField<String?>(
                                            key: ValueKey('uom_selector_${idx}_${activeUomId}_${_inventoryController.uoms.length}'),
                                            initialValue: activeUomId,
                                            isExpanded: true,
                                            isDense: true,
                                            decoration: const InputDecoration(labelText: 'UOM', isDense: true, border: OutlineInputBorder()),
                                            items: [
                                              const DropdownMenuItem(value: null, child: Text('-', style: TextStyle(fontSize: 12))),
                                              ..._inventoryController.uoms.map(
                                                (u) => DropdownMenuItem(value: u.id, child: Text(u.symbol, style: const TextStyle(fontSize: 12))),
                                              ),
                                            ],
                                            onChanged: (val) => setState(() => r.uomId = val),
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: TextField(
                                        controller: r.uomQtyController,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(labelText: 'UOM Qty', isDense: true, border: OutlineInputBorder()),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Quantity & Per
                              Expanded(
                                flex: 2,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: r.qtyController,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(labelText: 'Quantity *', isDense: true, border: OutlineInputBorder()),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Builder(
                                        builder: (context) {
                                          final isPerValid = _inventoryController.perUnits.any((p) => p.id == r.perId);
                                          final activePerId = isPerValid ? r.perId : null;
                                          return DropdownButtonFormField<String?>(
                                            key: ValueKey('per_selector_${idx}_${activePerId}_${_inventoryController.perUnits.length}'),
                                            initialValue: activePerId,
                                            isExpanded: true,
                                            isDense: true,
                                            decoration: const InputDecoration(labelText: 'Per', isDense: true, border: OutlineInputBorder()),
                                            items: [
                                              const DropdownMenuItem(value: null, child: Text('-', style: TextStyle(fontSize: 12))),
                                              ..._inventoryController.perUnits.map(
                                                (p) => DropdownMenuItem(value: p.id, child: Text(p.symbol, style: const TextStyle(fontSize: 12))),
                                              ),
                                            ],
                                            onChanged: (val) => setState(() => r.perId = val),
                                          );
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Delete row button
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
                                onPressed: _itemRows.length > 1 ? () => _removeItemRow(idx) : null,
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                    if (_programType.isProcessProgram)
                      _buildKnittingSettingsSection(),
                    const SizedBox(height: 12),

                    // Vehicle No & Narration (Optional)
                    Row(
                      children: [
                        Expanded(
                          flex: 1,
                          child: TextField(
                            controller: _vehicleNoController,
                            decoration: const InputDecoration(
                              labelText: 'Vehicle No. (Optional)',
                              hintText: 'e.g. TN 38 AB 1234',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: TextField(
                            controller: _narrationController,
                            decoration: const InputDecoration(
                              labelText: 'Narration / Remarks (Optional)',
                              hintText: 'Any special instructions...',
                              isDense: true,
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Actions
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.black12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    onPressed: _submit,
                    child: Text(_isEditMode ? 'Update ${_programType.label}' : 'Save ${_programType.label}'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

typedef ProcessProgramEntryDialog = DeliveryChallanEntryDialog;
