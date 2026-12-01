import '../../../admin/domain/entities/godown_entity.dart';

enum ProcessProgramType {
  deliveryChallan('DELIVERY_CHALLAN', 'Delivery Challan'),
  knittingProgram('KNITTING_PROGRAM', 'Knitting Program'),
  dyeingProgram('DYEING_PROGRAM', 'Dyeing Program');

  final String value;
  final String label;
  const ProcessProgramType(this.value, this.label);

  bool get isKnitting => this == ProcessProgramType.knittingProgram;
  bool get isDyeing => this == ProcessProgramType.dyeingProgram;
  bool get isDeliveryChallan => this == ProcessProgramType.deliveryChallan;
  bool get isProcessProgram => isKnitting || isDyeing;

  /// Whether gauge setting is applicable (knitting requires gauge; dyeing does not)
  bool get requiresGauge => this == ProcessProgramType.knittingProgram;

  /// Dynamic title for the printable program sheet
  String get sheetTitle {
    switch (this) {
      case ProcessProgramType.knittingProgram:
        return 'KNITTING PROGRAM';
      case ProcessProgramType.dyeingProgram:
        return 'DYEING PROGRAM';
      case ProcessProgramType.deliveryChallan:
        return 'DELIVERY CHALLAN';
    }
  }

  /// Dynamic section heading for settings on program sheet
  String get settingsTitle {
    switch (this) {
      case ProcessProgramType.knittingProgram:
        return 'Knitting Program Setting Details for Given Job Work';
      case ProcessProgramType.dyeingProgram:
        return 'Dyeing Program Setting Details for Given Job Work';
      case ProcessProgramType.deliveryChallan:
        return 'Delivery Challan Setting Details for Given Job Work';
    }
  }

  /// Label for party header in details
  String get partySectionTitle {
    switch (this) {
      case ProcessProgramType.knittingProgram:
        return 'Knitter / Unit Details';
      case ProcessProgramType.dyeingProgram:
        return 'Dyer / Unit Details';
      case ProcessProgramType.deliveryChallan:
        return 'Consignee (To)';
    }
  }

  /// Label for party name input/column
  String get partyNameLabel {
    switch (this) {
      case ProcessProgramType.knittingProgram:
        return 'Knitter / Unit';
      case ProcessProgramType.dyeingProgram:
        return 'Dyer / Unit';
      case ProcessProgramType.deliveryChallan:
        return 'Consignee (To)';
    }
  }

  /// Short process name for badges
  String get shortName {
    switch (this) {
      case ProcessProgramType.knittingProgram:
        return 'Knitting';
      case ProcessProgramType.dyeingProgram:
        return 'Dyeing';
      case ProcessProgramType.deliveryChallan:
        return 'Delivery Challan';
    }
  }

  /// Default document prefix for sequence
  String get defaultPrefix {
    switch (this) {
      case ProcessProgramType.knittingProgram:
        return 'KP';
      case ProcessProgramType.dyeingProgram:
        return 'DP';
      case ProcessProgramType.deliveryChallan:
        return 'DC';
    }
  }

  // Backward compatibility getter
  static ProcessProgramType get knittingCharge => ProcessProgramType.knittingProgram;

  static ProcessProgramType fromString(String? val) {
    if (val == null || val.isEmpty) return ProcessProgramType.deliveryChallan;
    final upper = val.toUpperCase();
    if (upper == 'KNITTING_CHARGE' || upper == 'KNITTING_PROGRAM') {
      return ProcessProgramType.knittingProgram;
    }
    if (upper == 'DYEING_PROGRAM' || upper == 'DYEING_CHARGE') {
      return ProcessProgramType.dyeingProgram;
    }
    for (final t in ProcessProgramType.values) {
      if (t.value.toUpperCase() == upper || t.name.toUpperCase() == upper) {
        return t;
      }
    }
    return ProcessProgramType.deliveryChallan;
  }
}

class DeliveryChallanPartyInfoEntity {
  final String godownId;
  final String partyId;
  final String name;
  final String address;
  final String state;
  final String gstin;
  final String phone;

  const DeliveryChallanPartyInfoEntity({
    this.godownId = '',
    this.partyId = '',
    this.name = '',
    this.address = '',
    this.state = 'TAMILNADU',
    this.gstin = '',
    this.phone = '',
  });
}

typedef ProcessProgramPartyInfoEntity = DeliveryChallanPartyInfoEntity;

class KnittingSettingLineEntity {
  final String id;
  final String description;
  final String dia;
  final String gauge;
  final String loopLength;
  final String value;
  final String remarks;

  const KnittingSettingLineEntity({
    this.id = '',
    this.description = '',
    this.dia = '',
    this.gauge = '',
    this.loopLength = '',
    this.value = '',
    this.remarks = '',
  });
}

class KnittingDetailsEntity {
  final String godownId;
  final String partyId;
  final String knitterName;
  final String address;
  final String phone;
  final String gstin;
  final String orderNo;
  final String fabricType;
  final String color;

  const KnittingDetailsEntity({
    this.godownId = '',
    this.partyId = '',
    this.knitterName = '',
    this.address = '',
    this.phone = '',
    this.gstin = '',
    this.orderNo = '',
    this.fabricType = '',
    this.color = '',
  });
}

typedef ProcessDetailsEntity = KnittingDetailsEntity;
typedef JobworkDetailsEntity = KnittingDetailsEntity;

class DeliveryChallanItemEntity {
  final String id;
  final String itemId;
  final String itemName;
  final String hsnCode;
  final String uomId;
  final String uomSymbol;
  final double uomQuantity;
  final double quantity;
  final double rate;
  final String perId;
  final String perSymbol;
  final double amount;

  const DeliveryChallanItemEntity({
    this.id = '',
    this.itemId = '',
    required this.itemName,
    this.hsnCode = '',
    this.uomId = '',
    this.uomSymbol = '',
    this.uomQuantity = 0.0,
    required this.quantity,
    this.rate = 0.0,
    this.perId = '',
    this.perSymbol = '',
    this.amount = 0.0,
  });
}

typedef ProcessProgramItemEntity = DeliveryChallanItemEntity;

class DeliveryChallanEntity {
  final String id;
  final String companyGodownId;
  final GodownEntity? companyGodown;
  final ProcessProgramType type;
  final String programNumber;
  final String dcNumber;
  final DateTime date;
  final bool isGst;
  final String stockTransferId;
  final String stockTransferNumber;
  final DeliveryChallanPartyInfoEntity consignor;
  final DeliveryChallanPartyInfoEntity consignee;
  final KnittingDetailsEntity? knittingDetails;
  final List<KnittingSettingLineEntity> knittingSettings;
  final List<DeliveryChallanItemEntity> items;
  final double totalQuantity;
  final double totalUomQuantity;
  final String vehicleNo;
  final String narration;
  final bool isActive;
  final String createdByName;
  final DateTime? createdAt;

  const DeliveryChallanEntity({
    required this.id,
    this.companyGodownId = '',
    this.companyGodown,
    this.type = ProcessProgramType.deliveryChallan,
    this.programNumber = '',
    required this.dcNumber,
    required this.date,
    this.isGst = false,
    this.stockTransferId = '',
    this.stockTransferNumber = '',
    this.consignor = const DeliveryChallanPartyInfoEntity(),
    this.consignee = const DeliveryChallanPartyInfoEntity(),
    this.knittingDetails,
    this.knittingSettings = const [],
    required this.items,
    this.totalQuantity = 0.0,
    this.totalUomQuantity = 0.0,
    this.vehicleNo = '',
    this.narration = '',
    this.isActive = true,
    this.createdByName = '',
    this.createdAt,
  });

  bool get isFromStockTransfer => stockTransferId.isNotEmpty;
  String get displayDocNumber => programNumber.isNotEmpty ? programNumber : dcNumber;
}

typedef ProcessProgramEntity = DeliveryChallanEntity;

class DeliveryChallanPaginationEntity {
  final int currentPage;
  final int totalPages;
  final int totalCount;
  final int limit;

  const DeliveryChallanPaginationEntity({
    this.currentPage = 1,
    this.totalPages = 1,
    this.totalCount = 0,
    this.limit = 20,
  });
}

typedef ProcessProgramPaginationEntity = DeliveryChallanPaginationEntity;

class DeliveryChallanListResultEntity {
  final List<DeliveryChallanEntity> challans;
  final DeliveryChallanPaginationEntity pagination;

  const DeliveryChallanListResultEntity({
    required this.challans,
    required this.pagination,
  });

  List<ProcessProgramEntity> get programs => challans;
}

typedef ProcessProgramListResultEntity = DeliveryChallanListResultEntity;
