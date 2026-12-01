import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mlf_frontend/core/di/service_locator.dart';
import 'package:mlf_frontend/features/admin/domain/entities/godown_entity.dart';
import 'package:mlf_frontend/features/admin/presentation/controllers/godown_controller.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/item_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/per_unit_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/uom_entity.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import 'package:mlf_frontend/features/delivery_challan/data/models/delivery_challan_model.dart';
import 'package:mlf_frontend/features/delivery_challan/domain/entities/delivery_challan_entity.dart';
import 'package:mlf_frontend/features/delivery_challan/domain/repositories/delivery_challan_repository.dart';
import 'package:mlf_frontend/features/delivery_challan/presentation/controllers/delivery_challan_controller.dart';
import 'package:mlf_frontend/features/delivery_challan/presentation/pages/delivery_challan_page.dart';
import 'package:mlf_frontend/features/delivery_challan/presentation/widgets/delivery_challan_dialog.dart';
import 'package:mlf_frontend/features/delivery_challan/presentation/widgets/delivery_challan_entry_dialog.dart';

class MockProcessProgramRepository implements ProcessProgramRepository {
  List<ProcessProgramEntity> mockPrograms = [];
  String? lastFetchedType;

  @override
  Future<DeliveryChallanListResultEntity> getDeliveryChallans({
    String? type,
    int page = 1,
    int limit = 20,
    String? fromDate,
    String? toDate,
    String? godownId,
    String? search,
    bool? isGst,
  }) async {
    lastFetchedType = type;
    final filtered = type != null
        ? mockPrograms.where((p) => p.type.value == type).toList()
        : mockPrograms;

    return DeliveryChallanListResultEntity(
      challans: filtered,
      pagination: DeliveryChallanPaginationEntity(
        currentPage: page,
        totalPages: 1,
        totalCount: filtered.length,
        limit: limit,
      ),
    );
  }

  @override
  Future<DeliveryChallanEntity> getDeliveryChallanById(String id) async {
    return mockPrograms.firstWhere((p) => p.id == id);
  }

  @override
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
  }) async {
    final actualType = type ?? ProcessProgramType.deliveryChallan;
    final newEntity = ProcessProgramEntity(
      id: 'pp_${DateTime.now().millisecondsSinceEpoch}',
      companyGodownId: companyGodownId ?? '',
      type: actualType,
      programNumber: programNumber ?? dcNumber ?? (actualType == ProcessProgramType.knittingProgram ? 'KP_0001' : 'DC_0001'),
      dcNumber: dcNumber ?? programNumber ?? (actualType == ProcessProgramType.knittingProgram ? 'KP_0001' : 'DC_0001'),
      date: date,
      isGst: isGst,
      consignor: DeliveryChallanPartyInfoEntity(name: consignor?.name ?? ''),
      consignee: DeliveryChallanPartyInfoEntity(name: consignee?.name ?? knittingDetails?.knitterName ?? ''),
      items: (items ?? []).map((it) => DeliveryChallanItemEntity(itemName: it.itemName, quantity: it.quantity)).toList(),
      knittingDetails: knittingDetails != null
          ? KnittingDetailsEntity(
              godownId: knittingDetails.godownId ?? '',
              knitterName: knittingDetails.knitterName,
              address: knittingDetails.address ?? '',
              phone: knittingDetails.phone ?? '',
              gstin: knittingDetails.gstin ?? '',
              orderNo: knittingDetails.orderNo ?? '',
              fabricType: knittingDetails.fabricType ?? '',
              color: knittingDetails.color ?? '',
            )
          : null,
      knittingSettings: knittingSettings != null
          ? knittingSettings
              .map((s) => KnittingSettingLineEntity(
                    description: s.description ?? '',
                    dia: s.dia ?? '',
                    gauge: s.gauge ?? '',
                    loopLength: s.loopLength ?? '',
                    value: s.value ?? '',
                    remarks: s.remarks ?? '',
                  ))
              .toList()
          : [],
      vehicleNo: vehicleNo ?? '',
      narration: narration ?? '',
    );
    mockPrograms.add(newEntity);
    return newEntity;
  }

  @override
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
  }) async {
    final idx = mockPrograms.indexWhere((p) => p.id == id);
    if (idx != -1) {
      final old = mockPrograms[idx];
      final updated = ProcessProgramEntity(
        id: old.id,
        companyGodownId: companyGodownId ?? old.companyGodownId,
        type: type ?? old.type,
        programNumber: programNumber ?? old.programNumber,
        dcNumber: dcNumber ?? old.dcNumber,
        date: date ?? old.date,
        isGst: isGst ?? old.isGst,
        consignor: old.consignor,
        consignee: old.consignee,
        items: old.items,
        knittingDetails: old.knittingDetails,
        knittingSettings: old.knittingSettings,
        vehicleNo: vehicleNo ?? old.vehicleNo,
        narration: narration ?? old.narration,
      );
      mockPrograms[idx] = updated;
      return updated;
    }
    throw Exception('Not found');
  }

  @override
  Future<void> deleteDeliveryChallan(String id) async {
    mockPrograms.removeWhere((p) => p.id == id);
  }
}

class FakeGodownController extends ChangeNotifier implements GodownController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  List<GodownEntity> get godowns => [];

  @override
  bool get isLoading => false;

  @override
  Future<void> fetchGodowns({int page = 1, bool reset = false}) async {}

  @override
  void setTypeFilter(dynamic filter) {}

  @override
  void setSearch(dynamic search) {}
}

class FakeInventoryController extends ChangeNotifier implements InventoryController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  List<GodownEntity> get godowns => [];

  @override
  List<ItemEntity> get items => [];

  @override
  List<UomEntity> get uoms => [];

  @override
  List<PerUnitEntity> get perUnits => [];

  @override
  Future<void> fetchMasters({bool force = false}) async {}

  @override
  Future<void> loadMasters({bool force = false}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final sl = ServiceLocator.instance;

  group('ProcessProgramType Enum Tests', () {
    test('ProcessProgramType has DELIVERY_CHALLAN, KNITTING_PROGRAM, and DYEING_PROGRAM with proper labels', () {
      expect(ProcessProgramType.values.length, 3);
      expect(ProcessProgramType.deliveryChallan.value, 'DELIVERY_CHALLAN');
      expect(ProcessProgramType.deliveryChallan.label, 'Delivery Challan');

      expect(ProcessProgramType.knittingProgram.value, 'KNITTING_PROGRAM');
      expect(ProcessProgramType.knittingProgram.label, 'Knitting Program');
      expect(ProcessProgramType.knittingProgram.requiresGauge, isTrue);

      expect(ProcessProgramType.dyeingProgram.value, 'DYEING_PROGRAM');
      expect(ProcessProgramType.dyeingProgram.label, 'Dyeing Program');
      expect(ProcessProgramType.dyeingProgram.requiresGauge, isFalse);
    });

    test('ProcessProgramType.fromString parses values case-insensitively with default fallback', () {
      expect(ProcessProgramType.fromString('DELIVERY_CHALLAN'), ProcessProgramType.deliveryChallan);
      expect(ProcessProgramType.fromString('delivery_challan'), ProcessProgramType.deliveryChallan);
      expect(ProcessProgramType.fromString('KNITTING_PROGRAM'), ProcessProgramType.knittingProgram);
      expect(ProcessProgramType.fromString('knitting_program'), ProcessProgramType.knittingProgram);
      expect(ProcessProgramType.fromString('DYEING_PROGRAM'), ProcessProgramType.dyeingProgram);
      expect(ProcessProgramType.fromString('dyeing_program'), ProcessProgramType.dyeingProgram);
      // Backward compatibility with KNITTING_CHARGE
      expect(ProcessProgramType.fromString('KNITTING_CHARGE'), ProcessProgramType.knittingProgram);
      expect(ProcessProgramType.fromString('knitting_charge'), ProcessProgramType.knittingProgram);
      expect(ProcessProgramType.fromString('UNKNOWN_VAL'), ProcessProgramType.deliveryChallan);
      expect(ProcessProgramType.fromString(null), ProcessProgramType.deliveryChallan);
    });
  });

  group('ProcessProgram Model & Serialization Tests', () {
    test('ProcessProgramModel parses type, programNumber, knittingDetails, and knittingSettings correctly', () {
      final json = {
        '_id': 'pp_01',
        'type': 'KNITTING_PROGRAM',
        'programNumber': 'KP_0001',
        'dcNumber': 'KP_0001',
        'date': '2026-11-29T10:00:00.000Z',
        'isGst': true,
        'consignor': {'name': 'Spinning Unit'},
        'consignee': {'name': 'Knitting Unit'},
        'knittingDetails': {
          'knitterName': 'Shiva Murugan Knits',
          'orderNo': 'ORD-101',
          'fabricType': 'Single Jersey',
          'color': 'Navy Blue',
        },
        'knittingSettings': [
          {'description': 'Body', 'dia': '30"', 'gauge': '24G', 'loopLength': '2.85', 'value': '160 GSM'}
        ],
        'items': [
          {'itemName': 'Cotton Cone 30s', 'quantity': 100, 'uomQuantity': 5}
        ],
        'totalQuantity': 100,
        'totalUomQuantity': 5,
        'vehicleNo': 'TN 38 AA 1122',
        'narration': 'Knitting process program',
      };

      final model = ProcessProgramModel.fromJson(json);
      expect(model.id, 'pp_01');
      expect(model.type, ProcessProgramType.knittingProgram);
      expect(model.programNumber, 'KP_0001');
      expect(model.dcNumber, 'KP_0001');
      expect(model.displayDocNumber, 'KP_0001');
      expect(model.knittingDetails?.knitterName, 'Shiva Murugan Knits');
      expect(model.knittingDetails?.orderNo, 'ORD-101');
      expect(model.knittingDetails?.fabricType, 'Single Jersey');
      expect(model.knittingDetails?.color, 'Navy Blue');
      expect(model.knittingSettings.length, 1);
      expect(model.knittingSettings.first.description, 'Body');
      expect(model.knittingSettings.first.loopLength, '2.85');
      expect(model.items.length, 1);
    });
  });

  group('ProcessProgram UI Dynamic Tabs Tests', () {
    late MockProcessProgramRepository mockRepo;
    late ProcessProgramController controller;

    setUp(() {
      sl.reset();

      mockRepo = MockProcessProgramRepository();
      controller = ProcessProgramController(repository: mockRepo);

      sl.register<DeliveryChallanController>(controller);
      sl.register<GodownController>(FakeGodownController());
      sl.register<InventoryController>(FakeInventoryController());
    });

    testWidgets('ProcessProgramPage dynamically renders tabs for all ProcessProgramType enum values', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Seed 1 Delivery Challan, 1 Knitting Program, and 1 Dyeing Program
      mockRepo.mockPrograms = [
        ProcessProgramEntity(
          id: 'pp_1',
          type: ProcessProgramType.deliveryChallan,
          programNumber: 'DC_0010',
          dcNumber: 'DC_0010',
          date: DateTime(2026, 11, 29),
          consignor: const DeliveryChallanPartyInfoEntity(name: 'Godown A'),
          consignee: const DeliveryChallanPartyInfoEntity(name: 'Godown B'),
          items: const [DeliveryChallanItemEntity(itemName: 'Fabric 30s', quantity: 50)],
        ),
        ProcessProgramEntity(
          id: 'pp_2',
          type: ProcessProgramType.knittingProgram,
          programNumber: 'KP_0020',
          dcNumber: 'KP_0020',
          date: DateTime(2026, 11, 29),
          consignor: const DeliveryChallanPartyInfoEntity(name: 'Godown C'),
          consignee: const DeliveryChallanPartyInfoEntity(name: 'Godown D'),
          knittingDetails: const KnittingDetailsEntity(
            knitterName: 'Murugan Knits',
            orderNo: 'ORD_99',
            fabricType: 'Single Jersey',
          ),
          items: const [DeliveryChallanItemEntity(itemName: 'Yarn 40s', quantity: 100)],
        ),
        ProcessProgramEntity(
          id: 'pp_3',
          type: ProcessProgramType.dyeingProgram,
          programNumber: 'DP_0030',
          dcNumber: 'DP_0030',
          date: DateTime(2026, 11, 29),
          consignor: const DeliveryChallanPartyInfoEntity(name: 'Godown E'),
          consignee: const DeliveryChallanPartyInfoEntity(name: 'Sri Krishna Dyeing'),
          knittingDetails: const KnittingDetailsEntity(
            knitterName: 'Sri Krishna Dyeing',
            orderNo: 'ORD_100',
            fabricType: 'Single Jersey',
            color: 'Navy Blue',
          ),
          items: const [DeliveryChallanItemEntity(itemName: 'Fabric Grey', quantity: 80)],
        ),
      ];

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProcessProgramPage(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Check Header has Jobwork Program
      expect(find.text('Jobwork Program'), findsOneWidget);

      // Check All tab is present
      expect(find.text('All'), findsOneWidget);

      // Check dynamic tabs are present matching the enum
      for (final type in ProcessProgramType.values) {
        expect(find.text(type.label), findsWidgets);
      }

      // Initial active tab is Delivery Challan
      expect(controller.selectedType, ProcessProgramType.deliveryChallan);
      expect(mockRepo.lastFetchedType, 'DELIVERY_CHALLAN');
      expect(find.text('DC_0010'), findsOneWidget);
      expect(find.text('KP_0020'), findsNothing);
      expect(find.text('DP_0030'), findsNothing);
      // In Delivery Challan specific tab, Type column is not required
      expect(find.text('Type'), findsNothing);
      expect(find.text('Consignor (From)'), findsOneWidget);
      expect(find.text('Total Qty'), findsOneWidget);

      // Tap All tab - now in All view list, Type column is displayed!
      await tester.tap(find.text('All').first);
      await tester.pumpAndSettle();

      expect(controller.isAllSelected, isTrue);
      expect(mockRepo.lastFetchedType, isNull);
      expect(find.text('Type'), findsOneWidget);
      expect(find.text('DC_0010'), findsOneWidget);
      expect(find.text('KP_0020'), findsOneWidget);
      expect(find.text('DP_0030'), findsOneWidget);
      expect(find.text('Knitting'), findsOneWidget);
      expect(find.text('Dyeing'), findsOneWidget);

      // Tap Knitting Program tab
      await tester.tap(find.text('Knitting Program').first);
      await tester.pumpAndSettle();

      expect(controller.selectedType, ProcessProgramType.knittingProgram);
      expect(mockRepo.lastFetchedType, 'KNITTING_PROGRAM');
      expect(find.text('KP_0020'), findsOneWidget);
      expect(find.text('DC_0010'), findsNothing);
      expect(find.text('DP_0030'), findsNothing);
      expect(find.text('Type'), findsNothing);
      expect(find.text('Knitter / Unit'), findsOneWidget);

      // Tap Dyeing Program tab
      await tester.tap(find.text('Dyeing Program').first);
      await tester.pumpAndSettle();

      expect(controller.selectedType, ProcessProgramType.dyeingProgram);
      expect(mockRepo.lastFetchedType, 'DYEING_PROGRAM');
      expect(find.text('DP_0030'), findsOneWidget);
      expect(find.text('KP_0020'), findsNothing);
      expect(find.text('DC_0010'), findsNothing);
      expect(find.text('Type'), findsNothing);
      expect(find.text('Dyer / Unit'), findsOneWidget);
    });

    test('ProcessProgramDialog generates HTML title and layout based on program type', () {
      final challanDC = ProcessProgramEntity(
        id: 'pp_1',
        type: ProcessProgramType.deliveryChallan,
        programNumber: 'DC_1001',
        dcNumber: 'DC_1001',
        date: DateTime(2026, 11, 29),
        consignor: const DeliveryChallanPartyInfoEntity(name: 'From Godown'),
        consignee: const DeliveryChallanPartyInfoEntity(name: 'To Godown'),
        items: const [DeliveryChallanItemEntity(itemName: 'Fabric', quantity: 20)],
      );

      final dcHtml = ProcessProgramDialog.generateHtmlChallan(challanDC);
      expect(dcHtml, contains('DELIVERY CHALLAN'));
      expect(dcHtml, contains('DC No.:</strong> DC_1001'));
      expect(dcHtml, contains('CONSIGNOR / DISPATCH FROM :'));
      expect(dcHtml, contains('Vehicle No. :'));

      final challanKP = ProcessProgramEntity(
        id: 'pp_2',
        type: ProcessProgramType.knittingProgram,
        programNumber: 'KP_2002',
        dcNumber: 'KP_2002',
        date: DateTime(2026, 11, 29),
        consignor: const DeliveryChallanPartyInfoEntity(name: 'M L FABRIC'),
        consignee: const DeliveryChallanPartyInfoEntity(name: 'Shiva Murugan Knits'),
        knittingDetails: const KnittingDetailsEntity(
          knitterName: 'Shiva Murugan Knits',
          orderNo: 'ORD-555',
          fabricType: 'Single Jersey',
        ),
        knittingSettings: const [
          KnittingSettingLineEntity(
            description: 'Body',
            dia: '30"',
            gauge: '24G',
            loopLength: '2.85',
            value: '160 GSM',
            remarks: 'Standard',
          )
        ],
        items: const [DeliveryChallanItemEntity(itemName: 'Knitting Yarn', quantity: 40)],
      );

      final kpHtml = ProcessProgramDialog.generateHtmlChallan(challanKP);
      expect(kpHtml, contains('KNITTING PROGRAM'));
      expect(kpHtml, contains('Program No.:</strong> KP_2002'));
      expect(kpHtml, contains('KNITTING UNIT / DETAILS :'));
      expect(kpHtml, contains('Shiva Murugan Knits'));
      expect(kpHtml, contains('KNITTING PROGRAM SETTING DETAILS FOR GIVEN JOB WORK'));
      expect(kpHtml, contains('Receiver\'s Signature'));
      expect(kpHtml, contains('Authorised Signatory'));
      // No vehicle number in knitting program footer
      expect(kpHtml, isNot(contains('Vehicle No. :')));
      // No Machine Details / Dia field in Knitting Program
      expect(kpHtml, isNot(contains('Machine / Dia')));
      // Fabric Type has increased font size and bold styling
      expect(kpHtml, contains('Fabric Type :'));
      expect(kpHtml, contains('font-size: 12.5px; font-weight: bold;'));
      expect(kpHtml, contains('Single Jersey'));
      // Table finishing and positioning
      expect(kpHtml, contains('border-bottom: 1.5px solid #000;'));
      expect(kpHtml, contains('height: calc(5in - 8mm) !important;'));
      expect(kpHtml, contains('margin-top: auto;'));

      // Test multiline setting description in HTML
      final challanKPMulti = ProcessProgramEntity(
        id: 'pp_multi',
        type: ProcessProgramType.knittingProgram,
        dcNumber: 'KP_2004',
        date: DateTime(2026, 11, 29),
        items: const [],
        knittingSettings: const [
          KnittingSettingLineEntity(
            description: 'Body\nCollar Rib',
            dia: '30"',
            gauge: '24G',
          ),
        ],
      );
      final kpMultiHtml = ProcessProgramDialog.generateHtmlChallan(challanKPMulti);
      expect(kpMultiHtml, contains('Body<br>Collar Rib'));
      expect(kpMultiHtml, contains('white-space: pre-line'));

      // Test knitting program without items
      final challanKPNoItems = ProcessProgramEntity(
        id: 'pp_3',
        type: ProcessProgramType.knittingProgram,
        programNumber: 'KP_2003',
        dcNumber: 'KP_2003',
        date: DateTime(2026, 11, 29),
        knittingDetails: const KnittingDetailsEntity(
          knitterName: 'Shiva Murugan Knits',
          orderNo: 'ORD-777',
        ),
        knittingSettings: const [
          KnittingSettingLineEntity(
            description: 'Body',
            dia: '30"',
            gauge: '24G',
            loopLength: '2.85',
          )
        ],
        items: const [],
      );
      final kpNoItemsHtml = ProcessProgramDialog.generateHtmlChallan(challanKPNoItems);
      expect(kpNoItemsHtml, contains('KNITTING PROGRAM'));
      expect(kpNoItemsHtml, isNot(contains('Description of Goods')));
      expect(kpNoItemsHtml, contains('KNITTING PROGRAM SETTING DETAILS FOR GIVEN JOB WORK'));
      // Narration is available even if empty for handwriting
      expect(kpNoItemsHtml, contains('Narration:'));

      // Test Dyeing Program HTML generation
      final challanDP = ProcessProgramEntity(
        id: 'pp_dyeing',
        type: ProcessProgramType.dyeingProgram,
        programNumber: 'DP_3003',
        dcNumber: 'DP_3003',
        date: DateTime(2026, 11, 29),
        consignor: const DeliveryChallanPartyInfoEntity(name: 'M L FABRIC'),
        consignee: const DeliveryChallanPartyInfoEntity(name: 'Sri Krishna Dyeing'),
        knittingDetails: const KnittingDetailsEntity(
          knitterName: 'Sri Krishna Dyeing',
          orderNo: 'ORD-DYE-888',
          fabricType: 'Single Jersey',
          color: 'Royal Blue',
        ),
        knittingSettings: const [
          KnittingSettingLineEntity(
            description: 'Dyeing Batch 1',
            dia: '32"',
            loopLength: '2.90',
            value: '180 GSM',
            remarks: 'Soft flow',
          )
        ],
        items: const [DeliveryChallanItemEntity(itemName: 'Fabric Grey', quantity: 75)],
      );

      final dpHtml = ProcessProgramDialog.generateHtmlChallan(challanDP);
      expect(dpHtml, contains('DYEING PROGRAM'));
      expect(dpHtml, contains('Program No.:</strong> DP_3003'));
      expect(dpHtml, contains('DYEING UNIT / DETAILS :'));
      expect(dpHtml, contains('Sri Krishna Dyeing'));
      expect(dpHtml, contains('DYEING PROGRAM SETTING DETAILS FOR GIVEN JOB WORK'));
      expect(dpHtml, contains('Fabric Type :'));
      expect(dpHtml, contains('Color :'));
      expect(dpHtml, contains('Royal Blue'));
      // Narration is available even if empty for handwriting
      expect(dpHtml, contains('Narration:'));
      // In Dyeing Program, Gauge is NOT required and NOT present in table header or cells
      expect(dpHtml, isNot(contains('<th style="width: 60px; text-align: center;">Gauge</th>')));
    });

    testWidgets('DeliveryChallanEntryDialog hides Goods/Items box and shows Color and Gauge for Knitting Program', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Open entry dialog with Knitting Program
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DeliveryChallanEntryDialog(
              initialProgramType: ProcessProgramType.knittingProgram,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Knitting Details and Knitting Program Setting Details are shown
      expect(find.text('Knitter / Unit Details'), findsOneWidget);
      expect(find.text('Knitting Program Setting Details for Given Job Work'), findsOneWidget);
      expect(find.text('Fabric Type'), findsOneWidget);
      expect(find.text('Color'), findsOneWidget);
      expect(find.text('Gauge'), findsOneWidget);
      expect(find.text('Machine Details / Dia'), findsNothing);

      // Verify Goods / Items section is NOT rendered
      expect(find.text('Goods / Items'), findsNothing);
      expect(find.text('Add Item Row'), findsNothing);
    });

    testWidgets('DeliveryChallanEntryDialog renders Color and hides Gauge for Dyeing Program', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Open entry dialog with Dyeing Program
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DeliveryChallanEntryDialog(
              initialProgramType: ProcessProgramType.dyeingProgram,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Dyer Details and Dyeing Program Setting Details are shown
      expect(find.text('Dyer / Unit Details'), findsOneWidget);
      expect(find.text('Dyeing Program Setting Details for Given Job Work'), findsOneWidget);
      expect(find.text('Fabric Type'), findsOneWidget);
      expect(find.text('Color'), findsOneWidget);

      // Gauge is NOT required for Dyeing Program
      expect(find.text('Gauge'), findsNothing);

      // Verify Goods / Items section is NOT rendered
      expect(find.text('Goods / Items'), findsNothing);
      expect(find.text('Add Item Row'), findsNothing);
    });

    testWidgets('DeliveryChallanEntryDialog shows Goods/Items box for Delivery Challan', (tester) async {
      tester.view.physicalSize = const Size(1200, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      // Open entry dialog with Delivery Challan
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DeliveryChallanEntryDialog(
              initialProgramType: ProcessProgramType.deliveryChallan,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Goods / Items is rendered
      expect(find.text('Goods / Items'), findsOneWidget);
      expect(find.text('Add Item Row'), findsOneWidget);

      // Verify Knitting sections are NOT rendered
      expect(find.text('Knitter / Unit Details'), findsNothing);
      expect(find.text('Dyer / Unit Details'), findsNothing);
      expect(find.text('Knitting Program Setting Details for Given Job Work'), findsNothing);
      expect(find.text('Dyeing Program Setting Details for Given Job Work'), findsNothing);
    });
  });
}
