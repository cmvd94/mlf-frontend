import 'package:flutter/foundation.dart';
import 'package:mlf_frontend/core/logger/app_logger.dart';
import 'package:mlf_frontend/core/utils/error_utils.dart';
import '../../domain/entities/proforma_invoice_entity.dart';
import '../../domain/repositories/proforma_invoice_repository.dart';
import '../../../stock_transfer/domain/entities/available_stock_entity.dart';

class ProformaInvoiceController extends ChangeNotifier {
  final ProformaInvoiceRepository repository;

  ProformaInvoiceController({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  bool _isLoadingAvailable = false;
  bool get isLoadingAvailable => _isLoadingAvailable;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  List<ProformaInvoiceEntity> _proformaInvoices = [];
  List<ProformaInvoiceEntity> get proformaInvoices => _proformaInvoices;

  int _totalCount = 0;
  int get totalCount => _totalCount;

  int _totalPages = 1;
  int get totalPages => _totalPages;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  List<AvailableStockEntity> _availableStocks = [];
  List<AvailableStockEntity> get availableStocks => _availableStocks;

  ProformaInvoiceEntity? _selectedProformaInvoice;
  ProformaInvoiceEntity? get selectedProformaInvoice => _selectedProformaInvoice;

  String? _searchQuery;
  String? get searchQuery => _searchQuery;

  String? _selectedPartyId;
  String? get selectedPartyId => _selectedPartyId;

  String? _selectedSalesTypeId;
  String? get selectedSalesTypeId => _selectedSalesTypeId;

  String? _selectedGodownId;
  String? get selectedGodownId => _selectedGodownId;

  String? _selectedItemId;
  String? get selectedItemId => _selectedItemId;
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

  void setSearchQuery(String? search) {
    _searchQuery = search;
    fetchProformaInvoices(page: 1, reset: true);
  }

  void setPartyFilter(String? partyId) {
    _selectedPartyId = partyId;
    fetchProformaInvoices(page: 1, reset: true);
  }

  void setSalesTypeFilter(String? salesTypeId) {
    _selectedSalesTypeId = salesTypeId;
    fetchProformaInvoices(page: 1, reset: true);
  }

  void setGodownFilter(String? godownId) {
    _selectedGodownId = godownId;
    fetchProformaInvoices(page: 1, reset: true);
  }

  void setItemFilter(String? value) { _selectedItemId = value; fetchProformaInvoices(page: 1, reset: true); }
  void setGstFilter(bool? value) { _isGstFilter = value; fetchProformaInvoices(page: 1, reset: true); }
  void setTypeFilter(String? value) { _selectedSalesTypeId = value; fetchProformaInvoices(page: 1, reset: true); }

  void setDateRange(DateTime? from, DateTime? to) {
    _fromDate = from;
    _toDate = to;
    fetchProformaInvoices(page: 1, reset: true);
  }

  void clearFilters() {
    _searchQuery = null;
    _selectedPartyId = null;
    _selectedItemId = null;
    _isGstFilter = null;
    _selectedSalesTypeId = null;
    _selectedSalesTypeId = null;
    _selectedGodownId = null;
    _fromDate = null;
    _toDate = null;
    fetchProformaInvoices(page: 1, reset: true);
  }

  Future<void> fetchProformaInvoices({int page = 1, bool reset = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fromStr = _fromDate?.toIso8601String().split('T').first;
      final toStr = _toDate?.toIso8601String().split('T').first;

      final result = await repository.getProformaInvoices(
        page: page,
        limit: 20,
        search: _searchQuery,
        partyId: _selectedPartyId,
        salesTypeId: _selectedSalesTypeId,
        godownId: _selectedGodownId,
        fromDate: fromStr,
        toDate: toStr,
        itemId: _selectedItemId,
        isGstBill: _isGstFilter,
      );

      _proformaInvoices = result.proformaInvoices;
      _totalCount = result.totalCount;
      _totalPages = result.totalPages;
      _currentPage = result.currentPage;

      AppLogger().i(
        'Fetched ${_proformaInvoices.length} proforma invoices (Page $page of $_totalPages)',
        tag: 'ProformaInvoiceCtrl',
      );
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error fetching proforma invoices: $e', tag: 'ProformaInvoiceCtrl');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchAvailableStocks({String? godownId, String? itemId, String? search, String? proformaInvoiceId}) async {
    _isLoadingAvailable = true;
    notifyListeners();

    try {
      _availableStocks = await repository.getAvailableStocks(
        godownId: godownId,
        itemId: itemId,
        search: search,
        proformaInvoiceId: proformaInvoiceId,
      );
      AppLogger().i(
        'Fetched ${_availableStocks.length} available stocks for proforma invoice',
        tag: 'ProformaInvoiceCtrl',
      );
    } catch (e) {
      AppLogger().e('Error fetching available stocks: $e', tag: 'ProformaInvoiceCtrl');
    } finally {
      _isLoadingAvailable = false;
      notifyListeners();
    }
  }

  Future<bool> createProformaInvoice({
    required DateTime date,
    required String salesTypeId,
    required String partyId,
    String? invoiceNo,
    String? dcNo,
    String? companyGodownId,
    required List<ProformaInvoiceItemInput> items,
    bool isGstBill = false,
    double gstPercentage = 0.0,
    String? notes,
    String? narration,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final created = await repository.createProformaInvoice(
        date: date,
        salesTypeId: salesTypeId,
        partyId: partyId,
        invoiceNo: invoiceNo,
        dcNo: dcNo,
        companyGodownId: companyGodownId,
        items: items,
        isGstBill: isGstBill,
        gstPercentage: gstPercentage,
        notes: notes,
        narration: narration,
      );

      _successMessage = 'Proforma Invoice ${created.proformaInvoiceNumber} created successfully!';
      AppLogger().i(_successMessage!, tag: 'ProformaInvoiceCtrl');
      await fetchProformaInvoices(page: 1, reset: true);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error creating proforma invoice: $e', tag: 'ProformaInvoiceCtrl');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateProformaInvoice(
    String id, {
    DateTime? date,
    String? salesTypeId,
    String? partyId,
    String? invoiceNo,
    String? dcNo,
    String? companyGodownId,
    List<ProformaInvoiceItemInput>? items,
    bool? isGstBill,
    double? gstPercentage,
    String? notes,
    String? narration,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final updated = await repository.updateProformaInvoice(
        id,
        date: date,
        salesTypeId: salesTypeId,
        partyId: partyId,
        invoiceNo: invoiceNo,
        dcNo: dcNo,
        companyGodownId: companyGodownId,
        items: items,
        isGstBill: isGstBill,
        gstPercentage: gstPercentage,
        notes: notes,
        narration: narration,
      );

      _successMessage = 'Proforma Invoice ${updated.proformaInvoiceNumber} updated successfully!';
      AppLogger().i(_successMessage!, tag: 'ProformaInvoiceCtrl');
      await fetchProformaInvoices(page: _currentPage, reset: true);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error updating proforma invoice: $e', tag: 'ProformaInvoiceCtrl');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProformaInvoice(String id) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await repository.deleteProformaInvoice(id);
      _successMessage = 'Proforma invoice deleted successfully!';
      AppLogger().i(_successMessage!, tag: 'ProformaInvoiceCtrl');
      await fetchProformaInvoices(page: _currentPage, reset: true);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger().e('Error deleting proforma invoice: $e', tag: 'ProformaInvoiceCtrl');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
