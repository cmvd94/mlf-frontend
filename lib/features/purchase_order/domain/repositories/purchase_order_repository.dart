import '../entities/purchase_order_entity.dart';

abstract class PurchaseOrderRepository {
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
  });

  Future<PurchaseOrderEntity> getPurchaseOrderById(String id);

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
  });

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
  });

  Future<void> deletePurchaseOrder(String id);
}
