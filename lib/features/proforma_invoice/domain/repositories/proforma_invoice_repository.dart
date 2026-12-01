import 'package:mlf_frontend/features/stock_transfer/domain/entities/available_stock_entity.dart';
import '../entities/proforma_invoice_entity.dart';

abstract class ProformaInvoiceRepository {
  Future<({List<ProformaInvoiceEntity> proformaInvoices, int totalCount, int totalPages, int currentPage})> getProformaInvoices({
    int page = 1,
    int limit = 20,
    String? search,
    String? partyId,
    String? salesTypeId,
    String? godownId,
    String? fromDate,
    String? toDate,
    String? itemId,
    bool? isGstBill,
  });

  Future<ProformaInvoiceEntity> getProformaInvoiceById(String id);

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
  });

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
  });

  Future<void> deleteProformaInvoice(String id);

  Future<List<AvailableStockEntity>> getAvailableStocks({
    String? godownId,
    String? itemId,
    String? search,
    String? proformaInvoiceId,
  });
}
