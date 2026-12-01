import 'package:mlf_frontend/features/auth/data/datasources/auth_local_data_source.dart';
import '../../domain/entities/purchase_order_entity.dart';
import '../../domain/repositories/purchase_order_repository.dart';
import '../datasources/purchase_order_remote_data_source.dart';

class PurchaseOrderRepositoryImpl implements PurchaseOrderRepository {
  final PurchaseOrderRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  PurchaseOrderRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  Future<String?> _getToken() async {
    return await localDataSource.getToken();
  }

  @override
  Future<PurchaseOrderListResultEntity> getPurchaseOrders({
    int page = 1,
    int limit = 20,
    String? search,
    String? partyId,
    String? itemId,
    String? purchaseTypeId,
    String? godownId,
    bool? isGstBill,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final token = await _getToken();
    return await remoteDataSource.getPurchaseOrders(
      page: page,
      limit: limit,
      search: search,
      partyId: partyId,
      itemId: itemId,
      purchaseTypeId: purchaseTypeId,
      godownId: godownId,
      isGstBill: isGstBill,
      startDate: startDate,
      endDate: endDate,
      token: token,
    );
  }

  @override
  Future<PurchaseOrderEntity> getPurchaseOrderById(String id) async {
    final token = await _getToken();
    return await remoteDataSource.getPurchaseOrderById(id, token: token);
  }

  @override
  Future<PurchaseOrderEntity> createPurchaseOrder({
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
    final token = await _getToken();
    final List<Map<String, dynamic>> itemsPayload = [];
    if (items != null && items.isNotEmpty) {
      itemsPayload.addAll(items.map((i) => i.toJson()));
    }

    final body = <String, dynamic>{
      'date': date.toIso8601String(),
      'partyId': partyId,
      'purchaseTypeId': purchaseTypeId,
      'companyGodownId': companyGodownId,
      if (godownId != null && godownId.isNotEmpty) 'godownId': godownId,
      'items': itemsPayload,
      if (isGstBill != null) 'isGstBill': isGstBill,
      if (gstPercentage != null) 'gstPercentage': gstPercentage,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
    };

    return await remoteDataSource.createPurchaseOrder(body, token: token);
  }

  @override
  Future<PurchaseOrderEntity> updatePurchaseOrder({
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
    final token = await _getToken();
    final body = <String, dynamic>{
      if (date != null) 'date': date.toIso8601String(),
      if (partyId != null) 'partyId': partyId,
      if (purchaseTypeId != null) 'purchaseTypeId': purchaseTypeId,
      if (companyGodownId != null) 'companyGodownId': companyGodownId,
      if (items != null) 'items': items.map((i) => i.toJson()).toList(),
      if (isGstBill != null) 'isGstBill': isGstBill,
      if (gstPercentage != null) 'gstPercentage': gstPercentage,
      if (notes != null) 'notes': notes,
    };

    return await remoteDataSource.updatePurchaseOrder(id, body, token: token);
  }

  @override
  Future<void> deletePurchaseOrder(String id) async {
    final token = await _getToken();
    await remoteDataSource.deletePurchaseOrder(id, token: token);
  }
}
