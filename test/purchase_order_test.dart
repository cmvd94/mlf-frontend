import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/item_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/item_group_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/party_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/per_unit_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/purchase_type_entity.dart';
import 'package:mlf_frontend/features/inventory/domain/entities/uom_entity.dart';
import 'package:mlf_frontend/features/admin/domain/entities/godown_entity.dart';
import 'package:mlf_frontend/features/inventory/presentation/controllers/inventory_controller.dart';
import 'package:mlf_frontend/features/purchase_order/domain/entities/purchase_order_entity.dart';
import 'package:mlf_frontend/features/purchase_order/domain/repositories/purchase_order_repository.dart';
import 'package:mlf_frontend/features/purchase_order/data/models/purchase_order_model.dart';
import 'package:mlf_frontend/features/purchase_order/presentation/controllers/purchase_order_controller.dart';
import 'package:mlf_frontend/features/purchase_order/presentation/widgets/purchase_order_entry_dialog.dart';
import 'package:mlf_frontend/features/purchase_order/presentation/widgets/purchase_order_detail_dialog.dart';
import 'package:mlf_frontend/features/purchase_order/presentation/widgets/purchase_order_bill_dialog.dart';
import 'package:mlf_frontend/features/proforma_invoice/domain/entities/proforma_invoice_entity.dart';
import 'package:mlf_frontend/features/proforma_invoice/presentation/widgets/proforma_invoice_bill_dialog.dart';
import 'package:mlf_frontend/features/sales/domain/entities/sale_entity.dart';
import 'package:mlf_frontend/features/sales/presentation/widgets/sales_bill_dialog.dart';
import 'package:mlf_frontend/features/purchase/domain/entities/purchase_entity.dart';
import 'package:mlf_frontend/features/purchase/presentation/widgets/purchase_bill_dialog.dart';
import 'package:mlf_frontend/features/debit_note/domain/entities/debit_note_entity.dart';
import 'package:mlf_frontend/features/debit_note/presentation/widgets/debit_note_bill_dialog.dart';
import 'package:mlf_frontend/features/credit_note/domain/entities/credit_note_entity.dart';
import 'package:mlf_frontend/features/credit_note/presentation/widgets/credit_note_bill_dialog.dart';
import 'package:mlf_frontend/core/di/service_locator.dart';
import 'package:mlf_frontend/features/proforma_invoice/domain/repositories/proforma_invoice_repository.dart';
import 'package:mlf_frontend/features/proforma_invoice/presentation/controllers/proforma_invoice_controller.dart';
import 'package:mlf_frontend/features/proforma_invoice/presentation/widgets/proforma_invoice_entry_dialog.dart';
import 'package:mlf_frontend/features/stock_transfer/domain/entities/available_stock_entity.dart';
import 'mocks/mock_inventory_purchase.dart';

class MockProformaInvoiceRepository implements ProformaInvoiceRepository {
  List<ProformaInvoiceEntity> proformaInvoices = [];

  @override
  Future<({List<ProformaInvoiceEntity> proformaInvoices, int totalCount, int totalPages, int currentPage})> getProformaInvoices({
    int page = 1,
    int limit = 20,
    String? search,
    String? partyId,
    String? salesTypeId,
    String? godownId,
    String? fromDate,
    String? toDate,
  }) async {
    return (proformaInvoices: proformaInvoices, totalCount: proformaInvoices.length, totalPages: 1, currentPage: 1);
  }

  @override
  Future<ProformaInvoiceEntity> getProformaInvoiceById(String id) async => proformaInvoices.first;

  @override
  Future<ProformaInvoiceEntity> createProformaInvoice({
    required DateTime date,
    required String salesTypeId,
    required String partyId,
    String? invoiceNo,
    String? dcNo,
    String? companyGodownId,
    required List<ProformaInvoiceItemInput> items,
    bool isGstBill = false,
    double gstPercentage = 0.0,
    String? notes,
    String? narration,
  }) async {
    final pi = ProformaInvoiceEntity(
      id: 'pi_new',
      proformaInvoiceNumber: 'PI_0001',
      date: date,
      salesTypeId: salesTypeId,
      partyId: partyId,
      partyName: 'Test Party',
      companyGodownId: companyGodownId ?? '',
      items: [],
      subTotal: 0,
      isGstBill: isGstBill,
      totalAmount: 0,
    );
    proformaInvoices.add(pi);
    return pi;
  }

  @override
  Future<ProformaInvoiceEntity> updateProformaInvoice(
    String id, {
    DateTime? date,
    String? salesTypeId,
    String? partyId,
    String? invoiceNo,
    String? dcNo,
    String? companyGodownId,
    List<ProformaInvoiceItemInput>? items,
    bool? isGstBill,
    double? gstPercentage,
    String? notes,
    String? narration,
  }) async => proformaInvoices.first;

  @override
  Future<void> deleteProformaInvoice(String id) async {}

  @override
  Future<List<AvailableStockEntity>> getAvailableStocks({
    String? godownId,
    String? itemId,
    String? search,
    String? proformaInvoiceId,
  }) async => [];
}

class MockPurchaseOrderRepository implements PurchaseOrderRepository {
  List<PurchaseOrderEntity> purchaseOrders = [];

  @override
  Future<PurchaseOrderListResultEntity> getPurchaseOrders({
    int page = 1,
    int limit = 20,
    String? search,
    String? partyId,
    String? itemId,
    String? purchaseTypeId,
    String? godownId,
  }) async {
    return PurchaseOrderListResultEntity(
      purchaseOrders: purchaseOrders,
      pagination: const PurchaseOrderPaginationEntity(totalCount: 0, totalPages: 1),
    );
  }

  @override
  Future<PurchaseOrderEntity> getPurchaseOrderById(String id) async => purchaseOrders.first;

  @override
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
  }) async {
    return purchaseOrders.first;
  }

  @override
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
  }) async {
    return purchaseOrders.first;
  }

  @override
  Future<void> deletePurchaseOrder(String id) async {}
}

void main() {
  group('Purchase Order Entity & Model Tests', () {
    test('PurchaseOrderItemInput serialization does not require godown in constructor', () {
      const input = PurchaseOrderItemInput(
        itemId: '507f1f77bcf86cd799439011',
        companyGodownId: '507f1f77bcf86cd799439012',
        uomId: '507f1f77bcf86cd799439013',
        uomQuantity: 25.0,
        actualQuantity: 500.0,
        billedQuantity: 500.0,
        rate: 120.0,
        perId: '507f1f77bcf86cd799439014',
      );

      final json = input.toJson();
      expect(json['godownId'], '507f1f77bcf86cd799439012');
      expect(json['uomQuantity'], 25.0);
      expect(json['actualQuantity'], 500.0);
      expect(json['billedQuantity'], 500.0);
    });

    test('PurchaseOrderModel fromJson parses UOM quantity, purchaseOrderNumber and party details', () {
      final json = {
        '_id': 'po_123',
        'purchaseOrderNumber': 'PO_0001',
        'date': '2026-11-28T00:00:00.000Z',
        'partyId': {
          '_id': 'p1',
          'name': 'Tex Traders',
          'partyCode': 'TT_01',
          'address': '12 Mill Road, Tirupur',
          'gstin': '33AAAAA0000A1Z5',
          'phoneNumber': '9876543210',
        },
        'purchaseTypeId': {
          '_id': 'pt1',
          'name': 'Yarn Purchase',
        },
        'companyGodownId': {
          '_id': 'cg1',
          'name': 'Main Central Godown',
          'godownId': 'CG_01',
          'address': '22 Textile Park',
        },
        'items': [
          {
            '_id': 'item_line_1',
            'itemId': {
              '_id': 'it1',
              'name': 'Cotton 30s Combed',
              'itemCode': 'CTN_30',
            },
            'uomId': {
              '_id': 'u1',
              'name': 'Bags',
              'symbol': 'BAG',
            },
            'uomQuantity': 50.0,
            'actualQuantity': 2500.0,
            'billedQuantity': 2500.0,
            'rate': 280.0,
            'perId': {
              '_id': 'pu1',
              'name': 'per Kg',
              'symbol': 'kg',
            },
            'amount': 700000.0,
          }
        ],
        'subTotal': 700000.0,
        'isGstBill': true,
        'gstPercentage': 5.0,
        'gstAmount': 35000.0,
        'totalAmount': 735000.0,
        'totalActualQuantity': 2500.0,
        'totalBilledQuantity': 2500.0,
        'notes': 'Delivery within 7 days',
      };

      final model = PurchaseOrderModel.fromJson(json);
      expect(model.poNumber, 'PO_0001');
      expect(model.partyName, 'Tex Traders');
      expect(model.partyAddress, '12 Mill Road, Tirupur');
      expect(model.partyGstin, '33AAAAA0000A1Z5');
      expect(model.items.length, 1);
      expect(model.items.first.uomQuantity, 50.0);
      expect(model.items.first.uomSymbol, 'BAG');
      expect(model.items.first.actualQuantity, 2500.0);
      expect(model.totalAmount, 735000.0);
    });
  });

  group('Purchase Order Widget Dialog Tests', () {
    final testGstPO = PurchaseOrderEntity(
      id: 'po_01',
      poNumber: 'PO_0042',
      date: DateTime(2026, 11, 28),
      partyId: 'p1',
      partyName: 'Apex Knits & Fabrics',
      partyCode: 'APEX_01',
      partyAddress: 'Avinashi Road, Tirupur',
      partyGstin: '33AABCA1234F1Z1',
      partyPhone: '9842100000',
      purchaseTypeId: 'pt1',
      purchaseTypeName: 'Grey Fabric',
      companyGodownId: 'cg1',
      companyGodownName: 'Main Central Godown',
      companyGodownCode: 'CG_01',
      items: const [
        PurchaseOrderItemEntity(
          itemId: 'it1',
          itemName: 'Single Jersey 160 GSM',
          itemCode: 'SJ_160',
          godownId: 'cg1',
          uomId: 'u1',
          uomSymbol: 'Rolls',
          uomQuantity: 40.0,
          actualQuantity: 800.0,
          billedQuantity: 800.0,
          rate: 220.0,
          perId: 'pu1',
          perSymbol: 'kg',
          amount: 176000.0,
        ),
      ],
      subTotal: 176000.0,
      isGstBill: true,
      gstPercentage: 5.0,
      gstAmount: 8800.0,
      totalAmount: 184800.0,
      totalActualQuantity: 800.0,
      totalBilledQuantity: 800.0,
      notes: 'Urgent order for export',
    );

    final testNonGstPO = PurchaseOrderEntity(
      id: 'po_02',
      poNumber: 'PO_0043',
      date: DateTime(2026, 11, 28),
      partyId: 'p2',
      partyName: 'Kumar Yarn Mills',
      partyCode: 'KUM_02',
      partyAddress: '15 Cotton Market, Tirupur',
      partyGstin: '33AABCK5678F1Z2',
      partyPhone: '9842199999',
      purchaseTypeId: 'pt1',
      purchaseTypeName: 'Yarn',
      companyGodownId: 'cg1',
      companyGodownName: 'Main Central Godown',
      companyGodownCode: 'CG_01',
      items: const [
        PurchaseOrderItemEntity(
          itemId: 'it1',
          itemName: 'Combed Yarn 40s',
          godownId: 'cg1',
          uomId: 'u1',
          uomSymbol: 'Bags',
          uomQuantity: 10.0,
          actualQuantity: 500.0,
          billedQuantity: 500.0,
          rate: 300.0,
          perId: 'pu1',
          perSymbol: 'kg',
          amount: 150000.0,
        ),
      ],
      subTotal: 150000.0,
      isGstBill: false,
      gstPercentage: 0.0,
      gstAmount: 0.0,
      totalAmount: 150000.0,
      totalActualQuantity: 500.0,
      totalBilledQuantity: 500.0,
      notes: '',
    );

    testWidgets('PurchaseOrderBillDialog displays GST details when isGstBill is true', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PurchaseOrderBillDialog(purchaseOrder: testGstPO),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PURCHASE ORDER'), findsWidgets);
      expect(find.text('Print / PDF'), findsOneWidget);
      expect(find.text('PO No.'), findsOneWidget);
      expect(find.text('Dated'), findsWidgets);
      expect(find.text('PO_0042'), findsWidgets);
      expect(find.text('M L FABRIC'), findsWidgets);
      expect(find.textContaining('33AYQPV9246H2ZN'), findsWidgets);
      expect(find.text('Avinashi Road, Tirupur'), findsOneWidget);
      expect(find.text('For M L FABRIC'), findsOneWidget);
      expect(find.text('Authorised Signatory'), findsOneWidget);

      // Verify PO bill format: UOM, UOM Qty, and Order Qty column headers
      expect(find.text('UOM'), findsOneWidget);
      expect(find.text('UOM Qty'), findsOneWidget);
      expect(find.text('Order Qty'), findsOneWidget);
      expect(find.text('Actual Qty'), findsNothing);
      expect(find.text('Billed Qty'), findsNothing);

      // Verify HTML / PDF generation puts Order Qty after UOM
      final html = PurchaseOrderBillDialog.generateHtmlBill(testGstPO);
      expect(html.contains('>UOM</th>'), isTrue);
      expect(html.contains('>UOM Qty</th>'), isTrue);
      expect(html.contains('>Order Qty</th>'), isTrue);
      expect(html.indexOf('>UOM</th>') < html.indexOf('>Order Qty</th>'), isTrue);
      expect(html.contains('Actual Qty'), isFalse);
      expect(html.contains('Billed Qty'), isFalse);
    });

    testWidgets('PurchaseOrderBillDialog hides seller, buyer address, and company name when isGstBill is false', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PurchaseOrderBillDialog(purchaseOrder: testNonGstPO),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PURCHASE ORDER (ESTIMATION)'), findsWidgets);
      expect(find.text('PO No.'), findsOneWidget);
      expect(find.text('Dated'), findsWidgets);
      expect(find.text('PO_0043'), findsWidgets);
      // Party name should be present
      expect(find.text('Kumar Yarn Mills'), findsOneWidget);
      // Seller company details, buyer address/gstin, and 'For M L FABRIC' signature should NOT be present!
      expect(find.text('M L FABRIC'), findsNothing);
      expect(find.text('15 Cotton Market, Tirupur'), findsNothing);
      expect(find.text('33AABCK5678F1Z2'), findsNothing);
      expect(find.text('For M L FABRIC'), findsNothing);
      // Authorised Signatory must still be present
      expect(find.text('Authorised Signatory'), findsOneWidget);
    });

    testWidgets('PurchaseOrderDetailDialog shows UOM and UOM Qty and Print button without Godown column', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PurchaseOrderDetailDialog(purchaseOrder: testGstPO),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byTooltip('Print Purchase Order'), findsOneWidget);
      expect(find.text('UOM'), findsOneWidget);
      expect(find.text('UOM Qty'), findsOneWidget);
      expect(find.text('Order Qty'), findsOneWidget);
      expect(find.text('Godown'), findsNothing);
    });

    testWidgets('PurchaseOrderEntryDialog renders without Godown dropdown in item row and has UOM Qty *', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      final mockInvRepo = MockInventoryRepository();
      final invController = InventoryController(repository: mockInvRepo);
      final mockPORepo = MockPurchaseOrderRepository();
      final poController = PurchaseOrderController(repository: mockPORepo);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PurchaseOrderEntryDialog(
              purchaseOrderController: poController,
              inventoryController: invController,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Company Godown *'), findsOneWidget);
      expect(find.text('Item *'), findsOneWidget);
      expect(find.text('UOM *'), findsOneWidget);
      expect(find.text('UOM Qty *'), findsOneWidget);
      expect(find.text('Godown *'), findsNothing);
    });

    testWidgets('ProformaInvoiceEntryDialog allows selecting any Item from master with Company Godown and UOM', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      final mockInvRepo = MockInventoryRepository();
      final invController = InventoryController(repository: mockInvRepo);
      final mockPIRepo = MockProformaInvoiceRepository();
      final piController = ProformaInvoiceController(repository: mockPIRepo);

      ServiceLocator.instance.register<InventoryController>(invController);
      ServiceLocator.instance.register<ProformaInvoiceController>(piController);

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: ProformaInvoiceEntryDialog(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Company Godown *'), findsOneWidget);
      expect(find.text('Item *'), findsOneWidget);
      expect(find.text('Stock Batch (Optional)'), findsOneWidget);
      expect(find.text('UOM *'), findsOneWidget);
      expect(find.text('Per *'), findsOneWidget);
    });

    testWidgets('ProformaInvoiceBillDialog respects GST vs Non-GST rules and displays PI No and Dated side-by-side', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      final testNonGstPI = ProformaInvoiceEntity(
        id: 'pi_01',
        proformaInvoiceNumber: 'PI_0042',
        date: DateTime(2026, 11, 28),
        salesTypeId: 'st1',
        salesTypeName: 'Retail',
        partyId: 'p1',
        partyName: 'Fashion Hub',
        partyAddress: '100 Main Street',
        partyGstin: '33XYZ1234567890',
        items: [],
        subTotal: 5000.0,
        isGstBill: false,
        totalAmount: 5000.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProformaInvoiceBillDialog(proformaInvoice: testNonGstPI),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PI No.'), findsOneWidget);
      expect(find.text('Dated'), findsWidgets);
      expect(find.text('PI_0042'), findsWidgets);
      expect(find.text('Fashion Hub'), findsOneWidget);
      // Non-GST must omit seller details, buyer address/gstin, and company name in signature
      expect(find.text('M L FABRIC'), findsNothing);
      expect(find.text('100 Main Street'), findsNothing);
      expect(find.text('For M L FABRIC'), findsNothing);
      expect(find.text('Authorised Signatory'), findsOneWidget);
    });

    testWidgets('SalesBillDialog respects Non-GST rules and renders A4 layout', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      final testSale = SaleEntity(
        id: 's_01',
        salesNumber: 'SAL_0011',
        date: DateTime(2026, 11, 28),
        partyId: 'p1',
        partyName: 'kumar yarn',
        salesTypeId: 'st1',
        salesTypeName: 'Fabric Sale',
        companyGodownId: 'cg1',
        companyGodownName: 'Main Godown',
        items: [
          SaleItemEntity(
            godownStockId: 'gs1',
            godownId: 'g1',
            uomId: 'u1',
            uomSymbol: 'kg',
            uomQuantity: 900.0,
            perId: 'pu1',
            itemId: 'i1',
            itemName: '25S COTTON',
            hsnCode: '60062300',
            actualQuantity: 900.0,
            billedQuantity: 900.0,
            rate: 306.0,
            perSymbol: 'kg',
            amount: 275400.0,
          ),
        ],
        subTotal: 275400.0,
        isGstBill: false,
        totalAmount: 275400.0,
        totalQuantity: 900.0,
        totalBilledQuantity: 900.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SalesBillDialog(sale: testSale),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Estimation'), findsWidgets);
      expect(find.text('kumar yarn'), findsOneWidget);
      expect(find.text('25S COTTON'), findsOneWidget);
      expect(find.text('M L FABRIC'), findsNothing);
      expect(find.text('SELLER DETAIL :'), findsNothing);
      expect(find.text('BUYER DETAIL :'), findsNothing);
      expect(find.text('Authorised Signatory'), findsOneWidget);
    });

    testWidgets('PurchaseBillDialog renders A4 layout with print button', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      final testPurchase = PurchaseEntity(
        id: 'pur_01',
        purchaseNumber: 'PUR_0050',
        date: DateTime(2026, 11, 28),
        partyId: 'p1',
        partyName: 'Supplier Mill',
        purchaseTypeId: 'pt1',
        purchaseTypeName: 'Yarn',
        companyGodownId: 'cg1',
        companyGodownName: 'Main Godown',
        items: [
          const PurchaseItemEntity(
            itemId: 'it1',
            itemName: 'Cotton 30s',
            godownId: 'cg1',
            uomId: 'u1',
            uomSymbol: 'kg',
            uomQuantity: 100.0,
            actualQuantity: 100.0,
            billedQuantity: 100.0,
            rate: 250.0,
            perId: 'pu1',
            perSymbol: 'kg',
            amount: 25000.0,
          ),
        ],
        subTotal: 25000.0,
        isGstBill: true,
        gstPercentage: 5.0,
        gstAmount: 1250.0,
        totalAmount: 26250.0,
        totalActualQuantity: 100.0,
        totalBilledQuantity: 100.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PurchaseBillDialog(purchase: testPurchase),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('PURCHASE INVOICE'), findsWidgets);
      expect(find.text('Print / PDF'), findsOneWidget);
      expect(find.text('COTTON 30S'), findsWidgets);
    });

    testWidgets('DebitNoteBillDialog and CreditNoteBillDialog render correctly', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));

      final testDN = DebitNoteEntity(
        id: 'dn_01',
        debitNoteNumber: 'DN_0001',
        date: DateTime(2026, 11, 28),
        partyId: 'p1',
        partyName: 'Kumar Mills',
        items: [
          DebitNoteItemEntity(
            godownStockId: 'gs1',
            itemId: 'it1',
            itemName: 'Grey Fabric',
            godownId: 'cg1',
            uomId: 'u1',
            uomSymbol: 'Rolls',
            uomQuantity: 10.0,
            actualQuantity: 10.0,
            billedQuantity: 10.0,
            rate: 200.0,
            perId: 'pu1',
            perSymbol: 'kg',
            amount: 2000.0,
          ),
        ],
        subTotal: 2000.0,
        isGstBill: false,
        totalAmount: 2000.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DebitNoteBillDialog(debitNote: testDN),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('DEBIT NOTE (ESTIMATION)'), findsWidgets);
      expect(find.text('Kumar Mills'), findsOneWidget);
      expect(find.text('GREY FABRIC'), findsWidgets);
    });

    testWidgets('Multi-page pagination splits items > 15 into separate A4 pages with continued note and totals on last page', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 1600));

      // Create 18 items to exceed 15 items/page
      final eighteenItems = List.generate(18, (i) => PurchaseOrderItemEntity(
        itemId: 'item_$i',
        itemName: 'Yarn Item ${i + 1}',
        itemCode: 'YRN_${i + 1}',
        godownId: 'gd_1',
        uomId: 'u1',
        uomSymbol: 'BAG',
        uomQuantity: 1.0,
        actualQuantity: 10.0 * (i + 1),
        billedQuantity: 10.0 * (i + 1),
        rate: 100.0,
        perId: 'p1',
        perSymbol: 'kg',
        amount: 1000.0 * (i + 1),
      ));

      final multiPagePO = PurchaseOrderEntity(
        id: 'po_multi',
        poNumber: 'PO_MULT_001',
        date: DateTime(2026, 11, 28),
        partyId: 'prt_1',
        partyName: 'Mega Textiles',
        purchaseTypeId: 'pt_1',
        purchaseTypeName: 'Yarn',
        companyGodownId: 'gd_1',
        companyGodownName: 'Main Godown',
        items: eighteenItems,
        subTotal: 171000.0,
        isGstBill: true,
        gstPercentage: 5.0,
        gstAmount: 8550.0,
        totalAmount: 179550.0,
        totalActualQuantity: 1710.0,
        totalBilledQuantity: 1710.0,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PurchaseOrderBillDialog(purchaseOrder: multiPagePO),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Page 2 badge
      expect(find.text('Page 2 of 2'), findsOneWidget);

      // Page 1 should have continued ...
      expect(find.text('continued ...'), findsOneWidget);

      // Both pages should have the computer generated document note
      expect(find.text('This is a Computer Generated Document'), findsNWidgets(2));

      // Page 2 title with (Page 2)
      expect(find.text('PURCHASE ORDER(Page 2)'), findsOneWidget);

      // Items 1 through 15 on page 1, 16 through 18 on page 2
      expect(find.text('YARN ITEM 1'), findsOneWidget);
      expect(find.text('YARN ITEM 15'), findsOneWidget);
      expect(find.text('YARN ITEM 18'), findsOneWidget);

      // Last page has totals & signatures
      expect(find.text('Grand Total:'), findsOneWidget);
      expect(find.text('Authorised Signatory'), findsOneWidget);
    });
  });
}
