import '../../../admin/data/models/godown_model.dart';
import '../../domain/entities/delivery_challan_entity.dart';

class DeliveryChallanPartyInfoModel extends DeliveryChallanPartyInfoEntity {
  const DeliveryChallanPartyInfoModel({
    super.godownId,
    super.partyId,
    super.name,
    super.address,
    super.state,
    super.gstin,
    super.phone,
  });

  factory DeliveryChallanPartyInfoModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const DeliveryChallanPartyInfoModel();

    String godownId = '';
    if (json['godownId'] is Map) {
      godownId = (json['godownId']['_id'] ?? '').toString();
    } else if (json['godownId'] != null) {
      godownId = json['godownId'].toString();
    }

    String partyId = '';
    if (json['partyId'] is Map) {
      partyId = (json['partyId']['_id'] ?? '').toString();
    } else if (json['partyId'] != null) {
      partyId = json['partyId'].toString();
    }

    return DeliveryChallanPartyInfoModel(
      godownId: godownId,
      partyId: partyId,
      name: (json['name'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      state: (json['state'] ?? 'TAMILNADU').toString(),
      gstin: (json['gstin'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
    );
  }
}

class KnittingSettingLineModel extends KnittingSettingLineEntity {
  const KnittingSettingLineModel({
    super.id,
    super.description,
    super.dia,
    super.gauge,
    super.loopLength,
    super.value,
    super.remarks,
  });

  factory KnittingSettingLineModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const KnittingSettingLineModel();
    return KnittingSettingLineModel(
      id: (json['_id'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      dia: (json['dia'] ?? '').toString(),
      gauge: (json['gauge'] ?? '').toString(),
      loopLength: (json['loopLength'] ?? '').toString(),
      value: (json['value'] ?? '').toString(),
      remarks: (json['remarks'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      if (dia.isNotEmpty) 'dia': dia,
      if (gauge.isNotEmpty) 'gauge': gauge,
      if (loopLength.isNotEmpty) 'loopLength': loopLength,
      if (value.isNotEmpty) 'value': value,
      if (remarks.isNotEmpty) 'remarks': remarks,
    };
  }
}

class KnittingDetailsModel extends KnittingDetailsEntity {
  const KnittingDetailsModel({
    super.godownId,
    super.partyId,
    super.knitterName,
    super.address,
    super.phone,
    super.gstin,
    super.orderNo,
    super.fabricType,
    super.color,
  });

  factory KnittingDetailsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const KnittingDetailsModel();

    String godownId = '';
    if (json['godownId'] is Map) {
      godownId = (json['godownId']['_id'] ?? '').toString();
    } else if (json['godownId'] != null) {
      godownId = json['godownId'].toString();
    }

    String partyId = '';
    if (json['partyId'] is Map) {
      partyId = (json['partyId']['_id'] ?? '').toString();
    } else if (json['partyId'] != null) {
      partyId = json['partyId'].toString();
    }

    return KnittingDetailsModel(
      godownId: godownId,
      partyId: partyId,
      knitterName: (json['knitterName'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      gstin: (json['gstin'] ?? '').toString(),
      orderNo: (json['orderNo'] ?? '').toString(),
      fabricType: (json['fabricType'] ?? '').toString(),
      color: (json['color'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (godownId.isNotEmpty) 'godownId': godownId,
      if (partyId.isNotEmpty) 'partyId': partyId,
      'knitterName': knitterName,
      if (address.isNotEmpty) 'address': address,
      if (phone.isNotEmpty) 'phone': phone,
      if (gstin.isNotEmpty) 'gstin': gstin,
      if (orderNo.isNotEmpty) 'orderNo': orderNo,
      if (fabricType.isNotEmpty) 'fabricType': fabricType,
      if (color.isNotEmpty) 'color': color,
    };
  }
}

typedef ProcessDetailsModel = KnittingDetailsModel;
typedef JobworkDetailsModel = KnittingDetailsModel;

class DeliveryChallanItemModel extends DeliveryChallanItemEntity {
  const DeliveryChallanItemModel({
    super.id,
    super.itemId,
    required super.itemName,
    super.hsnCode,
    super.uomId,
    super.uomSymbol,
    super.uomQuantity,
    required super.quantity,
    super.rate,
    super.perId,
    super.perSymbol,
    super.amount,
  });

  factory DeliveryChallanItemModel.fromJson(Map<String, dynamic> json) {
    String itemId = '';
    String hsnCode = (json['hsnCode'] ?? '').toString();
    String itemName = (json['itemName'] ?? '').toString();

    if (json['itemId'] is Map) {
      final itemMap = json['itemId'] as Map<String, dynamic>;
      itemId = (itemMap['_id'] ?? '').toString();
      if (itemName.isEmpty) {
        itemName = (itemMap['name'] ?? '').toString();
      }
      if (hsnCode.isEmpty) {
        hsnCode = (itemMap['hsnCode'] ?? '').toString();
      }
    } else if (json['itemId'] != null) {
      itemId = json['itemId'].toString();
    }

    String uomId = '';
    String uomSymbol = (json['uomSymbol'] ?? '').toString();
    if (json['uomId'] is Map) {
      final uomMap = json['uomId'] as Map<String, dynamic>;
      uomId = (uomMap['_id'] ?? '').toString();
      if (uomSymbol.isEmpty) {
        uomSymbol = (uomMap['symbol'] ?? uomMap['name'] ?? '').toString();
      }
    } else if (json['uomId'] != null) {
      uomId = json['uomId'].toString();
    }

    String perId = '';
    String perSymbol = (json['perSymbol'] ?? '').toString();
    if (json['perId'] is Map) {
      final perMap = json['perId'] as Map<String, dynamic>;
      perId = (perMap['_id'] ?? '').toString();
      if (perSymbol.isEmpty) {
        perSymbol = (perMap['symbol'] ?? perMap['name'] ?? '').toString();
      }
    } else if (json['perId'] != null) {
      perId = json['perId'].toString();
    }

    return DeliveryChallanItemModel(
      id: (json['_id'] ?? '').toString(),
      itemId: itemId,
      itemName: itemName.isNotEmpty ? itemName : 'Item',
      hsnCode: hsnCode,
      uomId: uomId,
      uomSymbol: uomSymbol,
      uomQuantity: (json['uomQuantity'] != null ? num.tryParse(json['uomQuantity'].toString())?.toDouble() : null) ?? 0.0,
      quantity: (json['quantity'] != null ? num.tryParse(json['quantity'].toString())?.toDouble() : null) ?? 0.0,
      rate: (json['rate'] != null ? num.tryParse(json['rate'].toString())?.toDouble() : null) ?? 0.0,
      perId: perId,
      perSymbol: perSymbol,
      amount: (json['amount'] != null ? num.tryParse(json['amount'].toString())?.toDouble() : null) ?? 0.0,
    );
  }
}

class DeliveryChallanModel extends DeliveryChallanEntity {
  const DeliveryChallanModel({
    required super.id,
    super.companyGodownId,
    super.companyGodown,
    super.type,
    super.programNumber,
    required super.dcNumber,
    required super.date,
    super.isGst,
    super.stockTransferId,
    super.stockTransferNumber,
    super.consignor,
    super.consignee,
    super.knittingDetails,
    super.knittingSettings,
    required super.items,
    super.totalQuantity,
    super.totalUomQuantity,
    super.vehicleNo,
    super.narration,
    super.isActive,
    super.createdByName,
    super.createdAt,
  });

  factory DeliveryChallanModel.fromJson(Map<String, dynamic> json) {
    String stockTransferId = '';
    String stockTransferNumber = '';
    if (json['stockTransferId'] is Map) {
      final stMap = json['stockTransferId'] as Map<String, dynamic>;
      stockTransferId = (stMap['_id'] ?? '').toString();
      stockTransferNumber = (stMap['transferNumber'] ?? '').toString();
    } else if (json['stockTransferId'] != null) {
      stockTransferId = json['stockTransferId'].toString();
    }

    String createdByName = '';
    if (json['createdBy'] is Map) {
      createdByName = (json['createdBy']['name'] ?? '').toString();
    }

    DateTime parsedDate;
    if (json['date'] != null) {
      parsedDate = DateTime.tryParse(json['date'].toString()) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    DateTime? createdAt;
    if (json['createdAt'] != null) {
      createdAt = DateTime.tryParse(json['createdAt'].toString());
    }

    final consignor = DeliveryChallanPartyInfoModel.fromJson(
      json['consignor'] as Map<String, dynamic>?,
    );
    final consignee = DeliveryChallanPartyInfoModel.fromJson(
      json['consignee'] as Map<String, dynamic>?,
    );

    final knittingDetails = json['knittingDetails'] != null
        ? KnittingDetailsModel.fromJson(json['knittingDetails'] as Map<String, dynamic>?)
        : null;

    final rawSettings = (json['knittingSettings'] as List<dynamic>?) ?? [];
    final knittingSettings = rawSettings
        .map((s) => KnittingSettingLineModel.fromJson(s as Map<String, dynamic>?))
        .toList();

    final itemsRaw = (json['items'] as List<dynamic>?) ?? [];
    final items = itemsRaw
        .map((it) => DeliveryChallanItemModel.fromJson(it as Map<String, dynamic>))
        .toList();

    final docNumber = (json['programNumber'] ?? json['dcNumber'] ?? '').toString();
    final type = ProcessProgramType.fromString(json['type']?.toString());

    String companyGodownId = '';
    GodownModel? companyGodown;
    if (json['companyGodownId'] is Map) {
      final cgMap = json['companyGodownId'] as Map<String, dynamic>;
      companyGodownId = (cgMap['_id'] ?? cgMap['id'] ?? '').toString();
      companyGodown = GodownModel.fromJson(cgMap);
    } else if (json['companyGodownId'] != null) {
      companyGodownId = json['companyGodownId'].toString();
    }

    return DeliveryChallanModel(
      id: (json['_id'] ?? '').toString(),
      companyGodownId: companyGodownId,
      companyGodown: companyGodown,
      type: type,
      programNumber: docNumber,
      dcNumber: docNumber,
      date: parsedDate,
      isGst: json['isGst'] == true,
      stockTransferId: stockTransferId,
      stockTransferNumber: stockTransferNumber,
      consignor: consignor,
      consignee: consignee,
      knittingDetails: knittingDetails,
      knittingSettings: knittingSettings,
      items: items,
      totalQuantity: (json['totalQuantity'] != null
              ? num.tryParse(json['totalQuantity'].toString())?.toDouble()
              : null) ??
          0.0,
      totalUomQuantity: (json['totalUomQuantity'] != null
              ? num.tryParse(json['totalUomQuantity'].toString())?.toDouble()
              : null) ??
          0.0,
      vehicleNo: (json['vehicleNo'] ?? '').toString(),
      narration: (json['narration'] ?? '').toString(),
      isActive: json['isActive'] != false,
      createdByName: createdByName,
      createdAt: createdAt,
    );
  }
}

typedef ProcessProgramModel = DeliveryChallanModel;
