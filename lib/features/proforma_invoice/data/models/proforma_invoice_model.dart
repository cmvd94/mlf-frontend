import '../../domain/entities/proforma_invoice_entity.dart';

class ProformaInvoiceItemModel extends ProformaInvoiceItemEntity {
  const ProformaInvoiceItemModel({
    super.id,
    super.godownStockId,
    required super.itemId,
    required super.itemName,
    super.itemCode = '',
    required super.godownId,
    super.godownName = '',
    super.godownCode = '',
    super.companyGodownId,
    super.companyGodownName = '',
    super.companyGodownCode = '',
    super.dcNo = '',
    super.lotNo = '',
    super.hsnCode = '',
    required super.uomId,
    required super.uomSymbol,
    required super.uomQuantity,
    required super.actualQuantity,
    required super.billedQuantity,
    super.quantity,
    required super.rate,
    required super.perId,
    required super.perSymbol,
    required super.amount,
  });

  factory ProformaInvoiceItemModel.fromJson(Map<String, dynamic> json) {
    String extractId(dynamic val) {
      if (val == null) return '';
      if (val is Map) return val['_id']?.toString() ?? val['id']?.toString() ?? '';
      return val.toString();
    }

    String extractName(dynamic val, [String field = 'name']) {
      if (val == null) return '';
      if (val is Map) return val[field]?.toString() ?? '';
      return '';
    }

    final itemObj = json['itemId'];
    final godownObj = json['godownId'];
    final companyGodownObj = json['companyGodownId'];
    final uomObj = json['uomId'];
    final perObj = json['perId'];
    final stockObj = json['godownStockId'];

    final actQty = (json['actualQuantity'] as num?)?.toDouble() ??
        (json['quantity'] as num?)?.toDouble() ??
        0.0;
    final bldQty = (json['billedQuantity'] as num?)?.toDouble() ?? actQty;

    return ProformaInvoiceItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      godownStockId: extractId(stockObj),
      itemId: extractId(itemObj),
      itemName: extractName(itemObj, 'name'),
      itemCode: extractName(itemObj, 'itemCode'),
      godownId: extractId(godownObj),
      godownName: extractName(godownObj, 'name'),
      godownCode: extractName(godownObj, 'godownId'),
      companyGodownId: extractId(companyGodownObj),
      companyGodownName: extractName(companyGodownObj, 'name'),
      companyGodownCode: extractName(companyGodownObj, 'godownId'),
      dcNo: json['dcNo']?.toString() ?? '',
      lotNo: json['lotNo']?.toString() ?? '',
      hsnCode: json['hsnCode']?.toString() ?? extractName(itemObj, 'hsnCode'),
      uomId: extractId(uomObj),
      uomSymbol: extractName(uomObj, 'symbol'),
      uomQuantity: (json['uomQuantity'] as num?)?.toDouble() ?? 1.0,
      actualQuantity: actQty,
      billedQuantity: bldQty,
      quantity: actQty,
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      perId: extractId(perObj),
      perSymbol: extractName(perObj, 'symbol'),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) '_id': id,
    if (godownStockId != null && godownStockId!.isNotEmpty) 'godownStockId': godownStockId,
    'itemId': itemId,
    'godownId': godownId,
    if (companyGodownId != null && companyGodownId!.isNotEmpty) 'companyGodownId': companyGodownId,
    'dcNo': dcNo,
    'lotNo': lotNo,
    'hsnCode': hsnCode,
    'uomId': uomId,
    'uomQuantity': uomQuantity,
    'actualQuantity': actualQuantity,
    'billedQuantity': billedQuantity,
    'quantity': actualQuantity,
    'rate': rate,
    'perId': perId,
    'amount': amount,
  };
}

class ProformaInvoiceModel extends ProformaInvoiceEntity {
  const ProformaInvoiceModel({
    required super.id,
    required super.proformaInvoiceNumber,
    super.invoiceNo = '',
    required super.date,
    super.salesTypeId = '',
    super.salesTypeName = '',
    super.salesTypeCode = '',
    required super.partyId,
    required super.partyName,
    super.partyCode = '',
    super.partyAddress = '',
    super.partyGstin = '',
    super.partyPhone = '',
    super.dcNo = '',
    super.companyGodownId = '',
    super.companyGodownName = '',
    super.companyGodownCode = '',
    required super.items,
    required super.subTotal,
    super.isGstBill = false,
    super.gstPercentage = 0.0,
    super.gstAmount = 0.0,
    required super.totalAmount,
    super.totalActualQuantity,
    super.totalBilledQuantity,
    super.totalQuantity,
    super.notes = '',
    super.narration = '',
    super.createdByName = '',
    super.createdAt,
  });

  factory ProformaInvoiceModel.fromJson(Map<String, dynamic> json) {
    String extractId(dynamic val) {
      if (val == null) return '';
      if (val is Map) return val['_id']?.toString() ?? val['id']?.toString() ?? '';
      return val.toString();
    }

    String extractField(dynamic val, String field) {
      if (val == null) return '';
      if (val is Map) return val[field]?.toString() ?? '';
      return '';
    }

    final partyObj = json['partyId'];
    final salesTypeObj = json['salesTypeId'];
    final companyGodownObj = json['companyGodownId'];
    final createdByObj = json['createdBy'];

    final rawItems = json['items'] as List<dynamic>? ?? [];
    final itemsList = rawItems
        .map((e) => ProformaInvoiceItemModel.fromJson(e as Map<String, dynamic>))
        .toList();

    DateTime parsedDate;
    try {
      parsedDate = json['date'] != null ? DateTime.parse(json['date'].toString()).toLocal() : DateTime.now();
    } catch (_) {
      parsedDate = DateTime.now();
    }

    DateTime? parsedCreatedAt;
    try {
      if (json['createdAt'] != null) {
        parsedCreatedAt = DateTime.parse(json['createdAt'].toString()).toLocal();
      }
    } catch (_) {}

    return ProformaInvoiceModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      proformaInvoiceNumber: json['proformaInvoiceNumber']?.toString() ?? '',
      invoiceNo: json['invoiceNo']?.toString() ?? '',
      date: parsedDate,
      salesTypeId: extractId(salesTypeObj),
      salesTypeName: extractField(salesTypeObj, 'name'),
      salesTypeCode: extractField(salesTypeObj, 'code'),
      partyId: extractId(partyObj),
      partyName: extractField(partyObj, 'name'),
      partyCode: extractField(partyObj, 'partyCode'),
      partyAddress: extractField(partyObj, 'address'),
      partyGstin: extractField(partyObj, 'gstin'),
      partyPhone: extractField(partyObj, 'phoneNumber'),
      dcNo: json['dcNo']?.toString() ?? '',
      companyGodownId: extractId(companyGodownObj),
      companyGodownName: extractField(companyGodownObj, 'name'),
      companyGodownCode: extractField(companyGodownObj, 'godownId'),
      items: itemsList,
      subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0.0,
      isGstBill: json['isGstBill'] as bool? ?? false,
      gstPercentage: (json['gstPercentage'] as num?)?.toDouble() ?? 0.0,
      gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0.0,
      totalAmount: (json['totalAmount'] as num?)?.toDouble() ?? 0.0,
      totalActualQuantity: (json['totalActualQuantity'] as num?)?.toDouble(),
      totalBilledQuantity: (json['totalBilledQuantity'] as num?)?.toDouble(),
      totalQuantity: (json['totalQuantity'] as num?)?.toDouble(),
      notes: json['notes']?.toString() ?? '',
      narration: json['narration']?.toString() ?? '',
      createdByName: extractField(createdByObj, 'name'),
      createdAt: parsedCreatedAt,
    );
  }
}
