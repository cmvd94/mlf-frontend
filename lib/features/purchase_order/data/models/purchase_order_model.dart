import '../../domain/entities/purchase_order_entity.dart';

class PurchaseOrderItemModel extends PurchaseOrderItemEntity {
  const PurchaseOrderItemModel({
    super.id,
    required super.itemId,
    required super.itemName,
    super.itemCode,
    super.itemStock,
    required super.godownId,
    super.godownName,
    super.godownCode,
    super.companyGodownId,
    super.companyGodownName,
    super.companyGodownCode,
    super.dcNo,
    super.lotNo,
    super.batchNo,
    required super.uomId,
    required super.uomSymbol,
    required super.uomQuantity,
    required super.actualQuantity,
    required super.billedQuantity,
    required super.rate,
    required super.perId,
    required super.perSymbol,
    required super.amount,
  });

  factory PurchaseOrderItemModel.fromJson(Map<String, dynamic> json) {
    final itemData = json['itemId'];
    final godownData = json['godownId'];
    final companyGodownData = json['companyGodownId'];
    final uomData = json['uomId'];
    final perData = json['perId'];

    return PurchaseOrderItemModel(
      id: json['_id']?.toString(),
      itemId: itemData is Map ? itemData['_id']?.toString() ?? '' : itemData?.toString() ?? '',
      itemName: itemData is Map ? itemData['name']?.toString() ?? '' : '',
      itemCode: itemData is Map ? itemData['itemCode']?.toString() ?? '' : '',
      itemStock: itemData is Map && itemData['currentStock'] != null
          ? (itemData['currentStock'] as num).toDouble()
          : 0.0,
      godownId: godownData is Map
          ? godownData['_id']?.toString() ?? ''
          : godownData?.toString() ?? '',
      godownName: godownData is Map ? godownData['name']?.toString() ?? '' : '',
      godownCode: godownData is Map ? godownData['godownId']?.toString() ?? '' : '',
      companyGodownId: companyGodownData is Map
          ? companyGodownData['_id']?.toString() ?? ''
          : companyGodownData?.toString(),
      companyGodownName: companyGodownData is Map ? companyGodownData['name']?.toString() ?? '' : '',
      companyGodownCode: companyGodownData is Map ? companyGodownData['godownId']?.toString() ?? '' : '',
      dcNo: json['dcNo']?.toString() ?? json['batchNo']?.toString() ?? '',
      lotNo: json['lotNo']?.toString() ?? '',
      batchNo: json['dcNo']?.toString() ?? json['batchNo']?.toString() ?? '',
      uomId: uomData is Map ? uomData['_id']?.toString() ?? '' : uomData?.toString() ?? '',
      uomSymbol: uomData is Map
          ? uomData['symbol']?.toString() ?? uomData['name']?.toString() ?? ''
          : '',
      uomQuantity: json['uomQuantity'] != null
          ? (json['uomQuantity'] as num).toDouble()
          : (json['actualQuantity'] as num?)?.toDouble() ?? 1.0,
      actualQuantity: json['actualQuantity'] != null
          ? (json['actualQuantity'] as num).toDouble()
          : 0.0,
      billedQuantity: json['billedQuantity'] != null
          ? (json['billedQuantity'] as num).toDouble()
          : 0.0,
      rate: json['rate'] != null ? (json['rate'] as num).toDouble() : 0.0,
      perId: perData is Map ? perData['_id']?.toString() ?? '' : perData?.toString() ?? '',
      perSymbol: perData is Map
          ? perData['symbol']?.toString() ?? perData['name']?.toString() ?? ''
          : '',
      amount: json['amount'] != null ? (json['amount'] as num).toDouble() : 0.0,
    );
  }
}

class PurchaseOrderModel extends PurchaseOrderEntity {
  const PurchaseOrderModel({
    required super.id,
    required super.poNumber,
    required super.date,
    required super.partyId,
    required super.partyName,
    super.partyCode,
    super.partyAddress,
    super.partyGstin,
    super.partyPhone,
    required super.purchaseTypeId,
    required super.purchaseTypeName,
    super.companyGodownId,
    super.companyGodownName,
    super.companyGodownCode,
    super.companyGodownAddress,
    super.companyGodownPincode,
    super.companyGodownState,
    super.companyGodownDistrict,
    super.items,
    super.subTotal,
    super.isGstBill,
    super.gstPercentage,
    super.gstAmount,
    super.totalAmount,
    super.totalActualQuantity,
    super.totalBilledQuantity,
    super.notes,
    super.createdByName,
    super.createdAt,
  });

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    final partyData = json['partyId'];
    final purchaseTypeData = json['purchaseTypeId'];
    final companyGodownData = json['companyGodownId'];
    final createdByData = json['createdBy'];

    List<PurchaseOrderItemModel> itemsList = [];
    if (json['items'] != null && json['items'] is List) {
      itemsList = (json['items'] as List)
          .map((item) => PurchaseOrderItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return PurchaseOrderModel(
      id: json['_id']?.toString() ?? '',
      poNumber: (json['poNumber'] != null && json['poNumber'].toString().trim().isNotEmpty)
          ? json['poNumber'].toString().trim()
          : (json['purchaseOrderNumber'] != null && json['purchaseOrderNumber'].toString().trim().isNotEmpty
              ? json['purchaseOrderNumber'].toString().trim()
              : (json['_id'] != null && json['_id'].toString().length >= 6
                  ? 'PO_${json['_id'].toString().substring(json['_id'].toString().length - 6).toUpperCase()}'
                  : (json['_id']?.toString() ?? ''))),
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString()) ?? DateTime.now()
          : DateTime.now(),
      partyId: partyData is Map ? partyData['_id']?.toString() ?? '' : partyData?.toString() ?? '',
      partyName: partyData is Map
          ? (partyData['name']?.toString() ?? partyData['partyName']?.toString() ?? '')
          : '',
      partyCode: partyData is Map
          ? (partyData['partyCode']?.toString() ?? partyData['partyId']?.toString() ?? '')
          : '',
      partyAddress: partyData is Map ? partyData['address']?.toString() ?? '' : '',
      partyGstin: partyData is Map ? partyData['gstin']?.toString() ?? '' : '',
      partyPhone: partyData is Map
          ? (partyData['phoneNumber']?.toString() ?? partyData['phone']?.toString() ?? '')
          : '',
      purchaseTypeId: purchaseTypeData is Map
          ? purchaseTypeData['_id']?.toString() ?? ''
          : purchaseTypeData?.toString() ?? '',
      purchaseTypeName: purchaseTypeData is Map ? purchaseTypeData['name']?.toString() ?? '' : '',
      companyGodownId: companyGodownData is Map
          ? companyGodownData['_id']?.toString() ?? ''
          : companyGodownData?.toString() ?? '',
      companyGodownName: companyGodownData is Map ? companyGodownData['name']?.toString() ?? '' : '',
      companyGodownCode: companyGodownData is Map ? companyGodownData['godownId']?.toString() ?? '' : '',
      companyGodownAddress: companyGodownData is Map ? companyGodownData['address']?.toString() ?? '' : '',
      companyGodownPincode: companyGodownData is Map ? companyGodownData['pincode']?.toString() ?? '' : '',
      companyGodownState: companyGodownData is Map ? companyGodownData['state']?.toString() ?? '' : '',
      companyGodownDistrict: companyGodownData is Map ? companyGodownData['district']?.toString() ?? '' : '',
      items: itemsList,
      subTotal: json['subTotal'] != null ? (json['subTotal'] as num).toDouble() : 0.0,
      isGstBill: json['isGstBill'] == true,
      gstPercentage: json['gstPercentage'] != null ? (json['gstPercentage'] as num).toDouble() : 0.0,
      gstAmount: json['gstAmount'] != null ? (json['gstAmount'] as num).toDouble() : 0.0,
      totalAmount: json['totalAmount'] != null ? (json['totalAmount'] as num).toDouble() : 0.0,
      totalActualQuantity: json['totalActualQuantity'] != null
          ? (json['totalActualQuantity'] as num).toDouble()
          : 0.0,
      totalBilledQuantity: json['totalBilledQuantity'] != null
          ? (json['totalBilledQuantity'] as num).toDouble()
          : 0.0,
      notes: json['notes']?.toString() ?? '',
      createdByName: createdByData is Map
          ? createdByData['name']?.toString() ?? createdByData['phoneNumber']?.toString() ?? ''
          : '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class PurchaseOrderListResultModel extends PurchaseOrderListResultEntity {
  const PurchaseOrderListResultModel({
    required super.purchaseOrders,
    required super.pagination,
  });

  factory PurchaseOrderListResultModel.fromJson(Map<String, dynamic> json) {
    final rawPOs = json['purchaseOrders'] as List<dynamic>? ?? [];
    final purchaseOrders = rawPOs
        .map((po) => PurchaseOrderModel.fromJson(po as Map<String, dynamic>))
        .toList();

    final paginationData = json['pagination'] as Map<String, dynamic>? ?? {};
    final pagination = PurchaseOrderPaginationEntity(
      currentPage: (paginationData['currentPage'] as num?)?.toInt() ?? 1,
      totalPages: (paginationData['totalPages'] as num?)?.toInt() ?? 0,
      totalCount: (paginationData['totalCount'] as num?)?.toInt() ?? 0,
      limit: (paginationData['limit'] as num?)?.toInt() ?? 20,
      hasNextPage: paginationData['hasNextPage'] == true,
      hasPreviousPage: paginationData['hasPreviousPage'] == true,
    );

    return PurchaseOrderListResultModel(
      purchaseOrders: purchaseOrders,
      pagination: pagination,
    );
  }
}
