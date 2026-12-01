import 'package:flutter/foundation.dart';
import 'package:mlf_frontend/core/logger/app_logger.dart';
import 'package:mlf_frontend/core/utils/error_utils.dart';
import '../../domain/entities/purchase_order_entity.dart';
import '../../domain/repositories/purchase_order_repository.dart';

class PurchaseOrderController extends ChangeNotifier {
  final PurchaseOrderRepository repository;

  PurchaseOrderController({required this.repository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _successMessage;
  String? get successMessage => _successMessage;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String? _purchaseTypeId;
  String? get purchaseTypeId => _purchaseTypeId;

  String? _itemId;
  String? get itemId => _itemId;

  bool? _isGstBill;
  bool? get isGstBill => _isGstBill;

  DateTime? _startDate;
  DateTime? get startDate => _startDate;

  DateTime? _endDate;
  DateTime? get endDate => _endDate;

  List<PurchaseOrderEntity> _purchaseOrders = [];
  List<PurchaseOrderEntity> get purchaseOrders => _purchaseOrders;

  PurchaseOrderPaginationEntity _pagination =
      const PurchaseOrderPaginationEntity();
  PurchaseOrderPaginationEntity get pagination => _pagination;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  int _limit = 20;
  int get limit => _limit;

  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    fetchPurchaseOrders();
  }

  void applyFilters({
    String? purchaseTypeId,
    String? itemId,
    bool? isGstBill,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    _purchaseTypeId = purchaseTypeId;
    _itemId = itemId;
    _isGstBill = isGstBill;
    _startDate = startDate;
    _endDate = endDate;
    _currentPage = 1;
    fetchPurchaseOrders(reset: true);
  }

  void clearFilters() => applyFilters();

  void setPage(int page) {
    if (page < 1 ||
        (page > _pagination.totalPages && _pagination.totalPages > 0)) {
      return;
    }
    _currentPage = page;
    fetchPurchaseOrders();
  }

  void nextPage() {
    if (_pagination.hasNextPage) {
      setPage(_currentPage + 1);
    }
  }

  void previousPage() {
    if (_pagination.hasPreviousPage) {
      setPage(_currentPage - 1);
    }
  }

  void setLimit(int newLimit) {
    if (_limit == newLimit) return;
    _limit = newLimit;
    _currentPage = 1;
    fetchPurchaseOrders();
  }

  Future<void> fetchPurchaseOrders({int? page, bool reset = false}) async {
    _isLoading = true;
    _errorMessage = null;
    if (reset) {
      _currentPage = page ?? 1;
    } else if (page != null) {
      _currentPage = page;
    }
    notifyListeners();

    try {
      final result = await repository.getPurchaseOrders(
        page: _currentPage,
        limit: _limit,
        search: _searchQuery,
        purchaseTypeId: _purchaseTypeId,
        itemId: _itemId,
        isGstBill: _isGstBill,
        startDate: _startDate,
        endDate: _endDate,
      );
      _purchaseOrders = result.purchaseOrders;
      _pagination = result.pagination;
      _currentPage = result.pagination.currentPage;
      AppLogger().i(
        'Loaded ${_purchaseOrders.length} purchase orders (Page $_currentPage of ${_pagination.totalPages}, Total: ${_pagination.totalCount})',
        tag: 'PurchaseOrderCtrl',
      );
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger()
          .e('Failed to load purchase orders: $e', tag: 'PurchaseOrderCtrl');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createPurchaseOrder({
    required DateTime date,
    required String partyId,
    required String purchaseTypeId,
    required String companyGodownId,
    String? godownId,
    List<PurchaseOrderItemInput>? items,
    bool? isGstBill,
    double? gstPercentage,
    String? notes,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await repository.createPurchaseOrder(
        date: date,
        partyId: partyId,
        purchaseTypeId: purchaseTypeId,
        companyGodownId: companyGodownId,
        godownId: godownId,
        items: items,
        isGstBill: isGstBill,
        gstPercentage: gstPercentage,
        notes: notes,
      );
      _successMessage = 'Purchase order created successfully';
      AppLogger()
          .i('Purchase order created successfully', tag: 'PurchaseOrderCtrl');
      await fetchPurchaseOrders(page: 1, reset: true);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger()
          .e('Failed to create purchase order: $e', tag: 'PurchaseOrderCtrl');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updatePurchaseOrder({
    required String id,
    DateTime? date,
    String? partyId,
    String? purchaseTypeId,
    String? companyGodownId,
    List<PurchaseOrderItemInput>? items,
    bool? isGstBill,
    double? gstPercentage,
    String? notes,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await repository.updatePurchaseOrder(
        id: id,
        date: date,
        partyId: partyId,
        purchaseTypeId: purchaseTypeId,
        companyGodownId: companyGodownId,
        items: items,
        isGstBill: isGstBill,
        gstPercentage: gstPercentage,
        notes: notes,
      );
      _successMessage = 'Purchase order updated successfully';
      AppLogger()
          .i('Purchase order updated successfully', tag: 'PurchaseOrderCtrl');
      await fetchPurchaseOrders(page: _currentPage);
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger()
          .e('Failed to update purchase order: $e', tag: 'PurchaseOrderCtrl');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> deletePurchaseOrder(String id) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      await repository.deletePurchaseOrder(id);
      _successMessage = 'Purchase order deleted successfully';
      AppLogger()
          .i('Purchase order deleted successfully', tag: 'PurchaseOrderCtrl');
      await fetchPurchaseOrders();
      return true;
    } catch (e) {
      _errorMessage = cleanErrorMessage(e);
      AppLogger()
          .e('Failed to delete purchase order: $e', tag: 'PurchaseOrderCtrl');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
