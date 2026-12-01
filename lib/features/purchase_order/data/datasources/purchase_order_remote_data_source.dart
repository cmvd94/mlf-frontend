import 'package:mlf_frontend/core/network/api_client.dart';
import 'package:mlf_frontend/core/network/api_endpoints.dart';
import '../models/purchase_order_model.dart';

abstract class PurchaseOrderRemoteDataSource {
  Future<PurchaseOrderListResultModel> getPurchaseOrders({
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
    String? token,
  });

  Future<PurchaseOrderModel> getPurchaseOrderById(String id, {String? token});

  Future<PurchaseOrderModel> createPurchaseOrder(Map<String, dynamic> body,
      {String? token});

  Future<PurchaseOrderModel> updatePurchaseOrder(
      String id, Map<String, dynamic> body,
      {String? token});

  Future<void> deletePurchaseOrder(String id, {String? token});
}

class PurchaseOrderRemoteDataSourceImpl
    implements PurchaseOrderRemoteDataSource {
  final ApiClient apiClient;

  PurchaseOrderRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<PurchaseOrderListResultModel> getPurchaseOrders({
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
    String? token,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null && search.isNotEmpty) 'search': search,
      if (partyId != null && partyId.isNotEmpty) 'partyId': partyId,
      if (itemId != null && itemId.isNotEmpty) 'itemId': itemId,
      if (purchaseTypeId != null && purchaseTypeId.isNotEmpty)
        'purchaseTypeId': purchaseTypeId,
      if (godownId != null && godownId.isNotEmpty) 'godownId': godownId,
      if (isGstBill != null) 'isGstBill': isGstBill,
      if (startDate != null) 'startDate': startDate.toIso8601String().split('T').first,
      if (endDate != null) 'endDate': endDate.toIso8601String().split('T').first,
    };

    final response = await apiClient.get(
      ApiEndpoints.getPurchaseOrderList,
      queryParams: queryParams,
      token: token,
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    return PurchaseOrderListResultModel.fromJson(data);
  }

  @override
  Future<PurchaseOrderModel> getPurchaseOrderById(String id,
      {String? token}) async {
    final response = await apiClient.get(
      ApiEndpoints.getPurchaseOrderById(id),
      token: token,
    );
    return PurchaseOrderModel.fromJson(
        response['data'] as Map<String, dynamic>);
  }

  @override
  Future<PurchaseOrderModel> createPurchaseOrder(Map<String, dynamic> body,
      {String? token}) async {
    final response = await apiClient.post(
      ApiEndpoints.createPurchaseOrder,
      body: body,
      token: token,
    );
    return PurchaseOrderModel.fromJson(
        response['data'] as Map<String, dynamic>);
  }

  @override
  Future<PurchaseOrderModel> updatePurchaseOrder(
      String id, Map<String, dynamic> body,
      {String? token}) async {
    final response = await apiClient.patch(
      ApiEndpoints.updatePurchaseOrder(id),
      body: body,
      token: token,
    );
    return PurchaseOrderModel.fromJson(
        response['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deletePurchaseOrder(String id, {String? token}) async {
    await apiClient.delete(
      ApiEndpoints.deletePurchaseOrder(id),
      token: token,
    );
  }
}
