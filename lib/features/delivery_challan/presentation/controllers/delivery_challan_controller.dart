import 'package:flutter/foundation.dart';
import 'package:mlf_frontend/core/logger/app_logger.dart';
import 'package:mlf_frontend/core/utils/error_utils.dart';
import '../../domain/entities/delivery_challan_entity.dart';
import '../../domain/repositories/delivery_challan_repository.dart';

class DeliveryChallanController extends ChangeNotifier {
  final DeliveryChallanRepository repository;

  DeliveryChallanController({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  List<DeliveryChallanEntity> _challans = [];
  List<DeliveryChallanEntity> get challans => _challans;

  DeliveryChallanPaginationEntity _pagination = const DeliveryChallanPaginationEntity();
  DeliveryChallanPaginationEntity get pagination => _pagination;

  DeliveryChallanEntity? _selectedChallan;
  DeliveryChallanEntity? get selectedChallan => _selectedChallan;

  // Process / Jobwork Program dynamic enum tab filter (null = All)
  ProcessProgramType? _selectedType = ProcessProgramType.deliveryChallan;
  ProcessProgramType? get selectedType => _selectedType;
  bool get isAllSelected => _selectedType == null;

  String? _searchQuery;
  String? get searchQuery => _searchQuery;

  String? _selectedItemId;
  String? get selectedItemId => _selectedItemId;

  String? _selectedGodownId;
  String? get selectedGodownId => _selectedGodownId;

  // null = All, true = GST only, false = Non-GST only
  bool? _isGstFilter;
  bool? get isGstFilter => _isGstFilter;

  DateTime? _fromDate;
  DateTime? get fromDate => _fromDate;

  DateTime? _toDate;
  DateTime? get toDate => _toDate;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void setSelectedType(ProcessProgramType? type) {
    if (_selectedType == type) return;
    _selectedType = type;
    fetchDeliveryChallans(page: 1, reset: true);
  }

  void setGstFilter(bool? isGst) {
    if (_isGstFilter == isGst) return;
    _isGstFilter = isGst;
    fetchDeliveryChallans(page: 1, reset: true);
  }

  void setItemFilter(String? value) { _selectedItemId = value; fetchDeliveryChallans(page: 1, reset: true); }

  void setGodownFilter(String? godownId) {
    _selectedGodownId = godownId;
    fetchDeliveryChallans(page: 1, reset: true);
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    fetchDeliveryChallans(page: 1, reset: true);
  }

  void setDateRange(DateTime? from, DateTime? to) {
    _fromDate = from;
    _toDate = to;
    fetchDeliveryChallans(page: 1, reset: true);
  }

  void clearFilters() {
    _searchQuery = null;
    _selectedGodownId = null;
    _selectedItemId = null;
    _isGstFilter = null;
    _fromDate = null;
    _toDate = null;
    fetchDeliveryChallans(page: 1, reset: true);
  }

  Future<void> fetchDeliveryChallans({int page = 1, bool reset = false}) async {
    _isLoading = true;
    _errorMessage = null;
    if (reset) {
      _challans = [];
    }
    notifyListeners();

    try {
      final fromStr = _fromDate != null
          ? '${_fromDate!.day.toString().padLeft(2, '0')}-${_fromDate!.month.toString().padLeft(2, '0')}-${_fromDate!.year}'
          : null;
      final toStr = _toDate != null
          ? '${_toDate!.day.toString().padLeft(2, '0')}-${_toDate!.month.toString().padLeft(2, '0')}-${_toDate!.year}'
          : null;

      final result = await repository.getDeliveryChallans(
        type: _selectedType?.value,
        page: page,
        limit: 20,
        search: _searchQuery,
        godownId: _selectedGodownId,
        fromDate: fromStr,
        toDate: toStr,
        isGst: _isGstFilter,
        itemId: _selectedItemId,
      );

      _challans = result.challans;
      _pagination = result.pagination;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error fetching delivery challans: $e', tag: 'DeliveryChallanController');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createDeliveryChallan({
    ProcessProgramType? type,
    String? companyGodownId,
    String? programNumber,
    String? dcNumber,
    required DateTime date,
    bool isGst = false,
    CreateDeliveryChallanPartyInfoInput? consignor,
    CreateDeliveryChallanPartyInfoInput? consignee,
    List<CreateDeliveryChallanItemInput>? items,
    CreateKnittingDetailsInput? knittingDetails,
    List<CreateKnittingSettingLineInput>? knittingSettings,
    String? vehicleNo,
    String? narration,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    final actualType = type ?? _selectedType ?? ProcessProgramType.knittingProgram;

    try {
      final created = await repository.createDeliveryChallan(
        type: actualType,
        companyGodownId: companyGodownId,
        programNumber: programNumber,
        dcNumber: dcNumber,
        date: date,
        isGst: isGst,
        consignor: consignor,
        consignee: consignee,
        items: items,
        knittingDetails: knittingDetails,
        knittingSettings: knittingSettings,
        vehicleNo: vehicleNo,
        narration: narration,
      );

      final label = actualType.label;
      _successMessage = '$label ${created.displayDocNumber} created successfully!';
      await fetchDeliveryChallans(page: 1, reset: true);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error creating process program: $e', tag: 'DeliveryChallanController');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateDeliveryChallan({
    required String id,
    ProcessProgramType? type,
    String? companyGodownId,
    String? programNumber,
    String? dcNumber,
    DateTime? date,
    bool? isGst,
    CreateDeliveryChallanPartyInfoInput? consignor,
    CreateDeliveryChallanPartyInfoInput? consignee,
    List<CreateDeliveryChallanItemInput>? items,
    CreateKnittingDetailsInput? knittingDetails,
    List<CreateKnittingSettingLineInput>? knittingSettings,
    String? vehicleNo,
    String? narration,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updated = await repository.updateDeliveryChallan(
        id: id,
        type: type,
        companyGodownId: companyGodownId,
        programNumber: programNumber,
        dcNumber: dcNumber,
        date: date,
        isGst: isGst,
        consignor: consignor,
        consignee: consignee,
        items: items,
        knittingDetails: knittingDetails,
        knittingSettings: knittingSettings,
        vehicleNo: vehicleNo,
        narration: narration,
      );

      _successMessage = 'Process program ${updated.displayDocNumber} updated successfully!';
      await fetchDeliveryChallans(page: _pagination.currentPage, reset: false);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error updating process program: $e', tag: 'DeliveryChallanController');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteDeliveryChallan(String id) async {
    _errorMessage = null;
    _successMessage = null;

    try {
      await repository.deleteDeliveryChallan(id);
      _successMessage = 'Process program deleted successfully!';
      await fetchDeliveryChallans(page: 1, reset: true);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error deleting process program: $e', tag: 'DeliveryChallanController');
      return false;
    } finally {
      notifyListeners();
    }
  }
}

typedef ProcessProgramController = DeliveryChallanController;
