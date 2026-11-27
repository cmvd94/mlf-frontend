class ProformaInvoiceItemEntity {
  final String? id;
  final String? godownStockId;
  final String itemId;
  final String itemName;
  final String itemCode;
  final String godownId;
  final String godownName;
  final String godownCode;
  final String? companyGodownId;
  final String companyGodownName;
  final String companyGodownCode;
  final String dcNo;
  final String lotNo;
  final String hsnCode;
  final String uomId;
  final String uomSymbol;
  final double uomQuantity;
  final double actualQuantity;
  final double billedQuantity;
  final double quantity; // Alias/fallback
  final double rate;
  final String perId;
  final String perSymbol;
  final double amount;

  const ProformaInvoiceItemEntity({
    this.id,
    this.godownStockId,
    required this.itemId,
    required this.itemName,
    this.itemCode = '',
    required this.godownId,
    this.godownName = '',
    this.godownCode = '',
    this.companyGodownId,
    this.companyGodownName = '',
    this.companyGodownCode = '',
    this.dcNo = '',
    this.lotNo = '',
    this.hsnCode = '',
    required this.uomId,
    required this.uomSymbol,
    required this.uomQuantity,
    required this.actualQuantity,
    required this.billedQuantity,
    double? quantity,
    required this.rate,
    required this.perId,
    required this.perSymbol,
    required this.amount,
  }) : quantity = quantity ?? actualQuantity;
}

class ProformaInvoiceItemInput {
  final String? godownStockId;
  final String? itemId;
  final String? godownId;
  final String? companyGodownId;
  final String dcNo;
  final String lotNo;
  final String hsnCode;
  final String? uomId;
  final double uomQuantity;
  final double actualQuantity;
  final double billedQuantity;
  final double quantity;
  final double rate;
  final String? perId;

  const ProformaInvoiceItemInput({
    this.godownStockId,
    this.itemId,
    this.godownId,
    this.companyGodownId,
    this.dcNo = '',
    this.lotNo = '',
    this.hsnCode = '',
    this.uomId,
    this.uomQuantity = 1.0,
    required this.actualQuantity,
    required this.billedQuantity,
    double? quantity,
    required this.rate,
    this.perId,
  }) : quantity = quantity ?? actualQuantity;

  Map<String, dynamic> toJson() => {
    if (godownStockId != null && godownStockId!.isNotEmpty) 'godownStockId': godownStockId,
    if (itemId != null && itemId!.isNotEmpty) 'itemId': itemId,
    if (godownId != null && godownId!.isNotEmpty) 'godownId': godownId,
    if (companyGodownId != null && companyGodownId!.isNotEmpty) 'companyGodownId': companyGodownId,
    if (dcNo.isNotEmpty) 'dcNo': dcNo,
    if (lotNo.isNotEmpty) 'lotNo': lotNo,
    if (hsnCode.isNotEmpty) 'hsnCode': hsnCode,
    if (uomId != null && uomId!.isNotEmpty) 'uomId': uomId,
    'uomQuantity': uomQuantity,
    'actualQuantity': actualQuantity,
    'billedQuantity': billedQuantity,
    'quantity': actualQuantity,
    'rate': rate,
    if (perId != null && perId!.isNotEmpty) 'perId': perId,
  };
}

class ProformaInvoiceEntity {
  final String id;
  final String proformaInvoiceNumber;
  final String invoiceNo;
  final DateTime date;
  final String salesTypeId;
  final String salesTypeName;
  final String salesTypeCode;
  final String partyId;
  final String partyName;
  final String partyCode;
  final String partyAddress;
  final String partyGstin;
  final String partyPhone;
  final String dcNo;
  final String companyGodownId;
  final String companyGodownName;
  final String companyGodownCode;
  final List<ProformaInvoiceItemEntity> items;
  final double subTotal;
  final bool isGstBill;
  final double gstPercentage;
  final double gstAmount;
  final double totalAmount;
  final double totalActualQuantity;
  final double totalBilledQuantity;
  final double totalQuantity;
  final String notes;
  final String narration;
  final String createdByName;
  final DateTime? createdAt;

  String get piNumber => proformaInvoiceNumber;

  const ProformaInvoiceEntity({
    required this.id,
    required this.proformaInvoiceNumber,
    this.invoiceNo = '',
    required this.date,
    this.salesTypeId = '',
    this.salesTypeName = '',
    this.salesTypeCode = '',
    required this.partyId,
    required this.partyName,
    this.partyCode = '',
    this.partyAddress = '',
    this.partyGstin = '',
    this.partyPhone = '',
    this.dcNo = '',
    this.companyGodownId = '',
    this.companyGodownName = '',
    this.companyGodownCode = '',
    required this.items,
    required this.subTotal,
    this.isGstBill = false,
    this.gstPercentage = 0.0,
    this.gstAmount = 0.0,
    required this.totalAmount,
    double? totalActualQuantity,
    double? totalBilledQuantity,
    double? totalQuantity,
    this.notes = '',
    this.narration = '',
    this.createdByName = '',
    this.createdAt,
  })  : totalActualQuantity = totalActualQuantity ?? totalQuantity ?? 0.0,
        totalBilledQuantity = totalBilledQuantity ?? totalQuantity ?? 0.0,
        totalQuantity = totalQuantity ?? totalActualQuantity ?? 0.0;
}
