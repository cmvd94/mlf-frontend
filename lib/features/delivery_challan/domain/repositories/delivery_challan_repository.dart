import '../entities/delivery_challan_entity.dart';

class CreateDeliveryChallanItemInput {
  final String? itemId;
  final String itemName;
  final String? hsnCode;
  final String? uomId;
  final String? uomSymbol;
  final double? uomQuantity;
  final double quantity;
  final double? rate;
  final String? perId;
  final String? perSymbol;
  final double? amount;

  const CreateDeliveryChallanItemInput({
    this.itemId,
    required this.itemName,
    this.hsnCode,
    this.uomId,
    this.uomSymbol,
    this.uomQuantity,
    required this.quantity,
    this.rate,
    this.perId,
    this.perSymbol,
    this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      if (itemId != null && itemId!.isNotEmpty) 'itemId': itemId,
      'itemName': itemName,
      if (hsnCode != null && hsnCode!.isNotEmpty) 'hsnCode': hsnCode,
      if (uomId != null && uomId!.isNotEmpty) 'uomId': uomId,
      if (uomSymbol != null && uomSymbol!.isNotEmpty) 'uomSymbol': uomSymbol,
      if (uomQuantity != null) 'uomQuantity': uomQuantity,
      'quantity': quantity,
      if (rate != null) 'rate': rate,
      if (perId != null && perId!.isNotEmpty) 'perId': perId,
      if (perSymbol != null && perSymbol!.isNotEmpty) 'perSymbol': perSymbol,
      if (amount != null) 'amount': amount,
    };
  }
}

typedef CreateProcessProgramItemInput = CreateDeliveryChallanItemInput;

class CreateDeliveryChallanPartyInfoInput {
  final String? godownId;
  final String? partyId;
  final String name;
  final String? address;
  final String? state;
  final String? gstin;
  final String? phone;

  const CreateDeliveryChallanPartyInfoInput({
    this.godownId,
    this.partyId,
    required this.name,
    this.address,
    this.state,
    this.gstin,
    this.phone,
  });

  Map<String, dynamic> toJson() {
    return {
      if (godownId != null && godownId!.isNotEmpty) 'godownId': godownId,
      if (partyId != null && partyId!.isNotEmpty) 'partyId': partyId,
      'name': name,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (state != null && state!.isNotEmpty) 'state': state,
      if (gstin != null && gstin!.isNotEmpty) 'gstin': gstin,
      if (phone != null && phone!.isNotEmpty) 'phone': phone,
    };
  }
}

typedef CreateProcessProgramPartyInfoInput = CreateDeliveryChallanPartyInfoInput;

class CreateKnittingSettingLineInput {
  final String? description;
  final String? dia;
  final String? gauge;
  final String? loopLength;
  final String? value;
  final String? remarks;

  const CreateKnittingSettingLineInput({
    this.description,
    this.dia,
    this.gauge,
    this.loopLength,
    this.value,
    this.remarks,
  });

  Map<String, dynamic> toJson() {
    return {
      if (description != null && description!.isNotEmpty) 'description': description,
      if (dia != null && dia!.isNotEmpty) 'dia': dia,
      if (gauge != null && gauge!.isNotEmpty) 'gauge': gauge,
      if (loopLength != null && loopLength!.isNotEmpty) 'loopLength': loopLength,
      if (value != null && value!.isNotEmpty) 'value': value,
      if (remarks != null && remarks!.isNotEmpty) 'remarks': remarks,
    };
  }
}

class CreateKnittingDetailsInput {
  final String? godownId;
  final String? partyId;
  final String knitterName;
  final String? address;
  final String? phone;
  final String? gstin;
  final String? orderNo;
  final String? fabricType;
  final String? color;

  const CreateKnittingDetailsInput({
    this.godownId,
    this.partyId,
    required this.knitterName,
    this.address,
    this.phone,
    this.gstin,
    this.orderNo,
    this.fabricType,
    this.color,
  });

  Map<String, dynamic> toJson() {
    return {
      if (godownId != null && godownId!.isNotEmpty) 'godownId': godownId,
      if (partyId != null && partyId!.isNotEmpty) 'partyId': partyId,
      'knitterName': knitterName,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (phone != null && phone!.isNotEmpty) 'phone': phone,
      if (gstin != null && gstin!.isNotEmpty) 'gstin': gstin,
      if (orderNo != null && orderNo!.isNotEmpty) 'orderNo': orderNo,
      if (fabricType != null && fabricType!.isNotEmpty) 'fabricType': fabricType,
      if (color != null && color!.isNotEmpty) 'color': color,
    };
  }
}

typedef CreateProcessDetailsInput = CreateKnittingDetailsInput;
typedef CreateJobworkDetailsInput = CreateKnittingDetailsInput;

abstract class DeliveryChallanRepository {
  Future<DeliveryChallanListResultEntity> getDeliveryChallans({
    String? type,
    int page = 1,
    int limit = 20,
    String? fromDate,
    String? toDate,
    String? godownId,
    String? search,
    bool? isGst,
    String? itemId,
  });

  Future<DeliveryChallanEntity> getDeliveryChallanById(String id);

  Future<DeliveryChallanEntity> createDeliveryChallan({
    ProcessProgramType? type,
    String? companyGodownId,
    String? programNumber,
    String? dcNumber,
    required DateTime date,
    bool isGst = false,
    CreateDeliveryChallanPartyInfoInput? consignor,
    CreateDeliveryChallanPartyInfoInput? consignee,
    List<CreateDeliveryChallanItemInput>? items,
    CreateKnittingDetailsInput? knittingDetails,
    List<CreateKnittingSettingLineInput>? knittingSettings,
    String? vehicleNo,
    String? narration,
  });

  Future<DeliveryChallanEntity> updateDeliveryChallan({
    required String id,
    ProcessProgramType? type,
    String? companyGodownId,
    String? programNumber,
    String? dcNumber,
    DateTime? date,
    bool? isGst,
    CreateDeliveryChallanPartyInfoInput? consignor,
    CreateDeliveryChallanPartyInfoInput? consignee,
    List<CreateDeliveryChallanItemInput>? items,
    CreateKnittingDetailsInput? knittingDetails,
    List<CreateKnittingSettingLineInput>? knittingSettings,
    String? vehicleNo,
    String? narration,
  });

  Future<void> deleteDeliveryChallan(String id);
}

typedef ProcessProgramRepository = DeliveryChallanRepository;
