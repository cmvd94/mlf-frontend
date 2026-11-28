class PurchaseOrderItemEntity {
  final String? id;
  final String itemId;
  final String itemName;
  final String itemCode;
  final double itemStock;
  final String godownId;
  final String godownName;
  final String godownCode;
  final String? companyGodownId;
  final String companyGodownName;
  final String companyGodownCode;
  final String dcNo;
  final String lotNo;
  String get batchNo => dcNo;
  final String uomId;
  final String uomSymbol;
  final double uomQuantity;
  final double actualQuantity;
  final double billedQuantity;
  final double rate;
  final String perId;
  final String perSymbol;
  final double amount;

  const PurchaseOrderItemEntity({
    this.id,
    required this.itemId,
    required this.itemName,
    this.itemCode = '',
    this.itemStock = 0.0,
    this.godownId = '',
    this.godownName = '',
    this.godownCode = '',
    this.companyGodownId,
    this.companyGodownName = '',
    this.companyGodownCode = '',
    this.dcNo = '',
    this.lotNo = '',
    String batchNo = '',
    required this.uomId,
    required this.uomSymbol,
    required this.uomQuantity,
    required this.actualQuantity,
    required this.billedQuantity,
    required this.rate,
    required this.perId,
    required this.perSymbol,
    required this.amount,
  });
}

class PurchaseOrderItemInput {
  final String? id;
  final String itemId;
  final String godownId;
  final String? companyGodownId;
  final String dcNo;
  final String lotNo;
  String get batchNo => dcNo;
  final String uomId;
  final double uomQuantity;
  final double actualQuantity;
  final double billedQuantity;
  final double rate;
  final String perId;

  const PurchaseOrderItemInput({
    this.id,
    required this.itemId,
    this.godownId = '',
    this.companyGodownId,
    this.dcNo = '',
    this.lotNo = '',
    String batchNo = '',
    required this.uomId,
    required this.uomQuantity,
    required this.actualQuantity,
    required this.billedQuantity,
    required this.rate,
    required this.perId,
  });

  Map<String, dynamic> toJson() => {
    if (id != null && id!.isNotEmpty) '_id': id,
    'itemId': itemId,
    'godownId': godownId.isNotEmpty ? godownId : (companyGodownId ?? ''),
    if (companyGodownId != null && companyGodownId!.isNotEmpty) 'companyGodownId': companyGodownId,
    'dcNo': dcNo.isNotEmpty ? dcNo : batchNo,
    'lotNo': lotNo,
    'batchNo': dcNo.isNotEmpty ? dcNo : batchNo,
    'uomId': uomId,
    'uomQuantity': uomQuantity,
    'actualQuantity': actualQuantity,
    'billedQuantity': billedQuantity,
    'rate': rate,
    'perId': perId,
  };
}

class PurchaseOrderEntity {
  final String id;
  final String poNumber;
  final DateTime date;
  final String partyId;
  final String partyName;
  final String partyCode;
  final String partyAddress;
  final String partyGstin;
  final String partyPhone;
  final String purchaseTypeId;
  final String purchaseTypeName;
  final String companyGodownId;
  final String companyGodownName;
  final String companyGodownCode;
  final String companyGodownAddress;
  final String companyGodownPincode;
  final String companyGodownState;
  final String companyGodownDistrict;
  final List<PurchaseOrderItemEntity> items;
  final double subTotal;
  final bool isGstBill;
  final double gstPercentage;
  final double gstAmount;
  final double totalAmount;
  final double totalActualQuantity;
  final double totalBilledQuantity;
  final String notes;
  final String createdByName;
  final DateTime? createdAt;

  const PurchaseOrderEntity({
    required this.id,
    required this.poNumber,
    required this.date,
    required this.partyId,
    required this.partyName,
    this.partyCode = '',
    this.partyAddress = '',
    this.partyGstin = '',
    this.partyPhone = '',
    required this.purchaseTypeId,
    required this.purchaseTypeName,
    this.companyGodownId = '',
    this.companyGodownName = '',
    this.companyGodownCode = '',
    this.companyGodownAddress = '',
    this.companyGodownPincode = '',
    this.companyGodownState = '',
    this.companyGodownDistrict = '',
    this.items = const [],
    this.subTotal = 0.0,
    this.isGstBill = false,
    this.gstPercentage = 0.0,
    this.gstAmount = 0.0,
    this.totalAmount = 0.0,
    this.totalActualQuantity = 0.0,
    this.totalBilledQuantity = 0.0,
    this.notes = '',
    this.createdByName = '',
    this.createdAt,
  });
}

class PurchaseOrderPaginationEntity {
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final int limit;
  final bool hasNextPage;
  final bool hasPreviousPage;

  const PurchaseOrderPaginationEntity({
    this.currentPage = 1,
    this.totalPages = 0,
    this.totalCount = 0,
    this.limit = 20,
    this.hasNextPage = false,
    this.hasPreviousPage = false,
  });
}

class PurchaseOrderListResultEntity {
  final List<PurchaseOrderEntity> purchaseOrders;
  final PurchaseOrderPaginationEntity pagination;

  const PurchaseOrderListResultEntity({
    required this.purchaseOrders,
    required this.pagination,
  });
}
