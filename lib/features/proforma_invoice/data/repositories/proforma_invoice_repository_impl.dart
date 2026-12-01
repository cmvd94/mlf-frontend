import 'package:mlf_frontend/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mlf_frontend/features/stock_transfer/domain/entities/available_stock_entity.dart';
import '../../domain/entities/proforma_invoice_entity.dart';
import '../../domain/repositories/proforma_invoice_repository.dart';
import '../datasources/proforma_invoice_remote_data_source.dart';

class ProformaInvoiceRepositoryImpl implements ProformaInvoiceRepository {
  final ProformaInvoiceRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  ProformaInvoiceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  Future<String?> _getToken() async {
    return await localDataSource.getToken();
  }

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
    String? itemId,
    bool? isGstBill,
  }) async {
    final token = await _getToken();
    return await remoteDataSource.getProformaInvoices(
      page: page,
      limit: limit,
      search: search,
      partyId: partyId,
      salesTypeId: salesTypeId,
      godownId: godownId,
      fromDate: fromDate,
      toDate: toDate,
      itemId: itemId,
      isGstBill: isGstBill,
      token: token,
    );
  }

  @override
  Future<ProformaInvoiceEntity> getProformaInvoiceById(String id) async {
    final token = await _getToken();
    return await remoteDataSource.getProformaInvoiceById(id, token: token);
  }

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
    final token = await _getToken();
    final body = {
      'date': date.toIso8601String().split('T').first,
      'salesTypeId': salesTypeId,
      'partyId': partyId,
      if (invoiceNo != null && invoiceNo.isNotEmpty) 'invoiceNo': invoiceNo,
      if (dcNo != null && dcNo.isNotEmpty) 'dcNo': dcNo,
      if (companyGodownId != null && companyGodownId.isNotEmpty) 'companyGodownId': companyGodownId,
      'items': items.map((e) => e.toJson()).toList(),
      'isGstBill': isGstBill,
      if (isGstBill) 'gstPercentage': gstPercentage,
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      if (narration != null && narration.isNotEmpty) 'narration': narration,
    };

    return await remoteDataSource.createProformaInvoice(body, token: token);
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
  }) async {
    final token = await _getToken();
    final body = <String, dynamic>{
      if (date != null) 'date': date.toIso8601String().split('T').first,
      if (salesTypeId != null) 'salesTypeId': salesTypeId,
      if (partyId != null) 'partyId': partyId,
      if (invoiceNo != null) 'invoiceNo': invoiceNo,
      if (dcNo != null) 'dcNo': dcNo,
      if (companyGodownId != null) 'companyGodownId': companyGodownId,
      if (items != null) 'items': items.map((e) => e.toJson()).toList(),
      if (isGstBill != null) 'isGstBill': isGstBill,
      if (gstPercentage != null) 'gstPercentage': gstPercentage,
      if (notes != null) 'notes': notes,
      if (narration != null) 'narration': narration,
    };

    return await remoteDataSource.updateProformaInvoice(id, body, token: token);
  }

  @override
  Future<void> deleteProformaInvoice(String id) async {
    final token = await _getToken();
    await remoteDataSource.deleteProformaInvoice(id, token: token);
  }

  @override
  Future<List<AvailableStockEntity>> getAvailableStocks({
    String? godownId,
    String? itemId,
    String? search,
    String? proformaInvoiceId,
  }) async {
    final token = await _getToken();
    return await remoteDataSource.getAvailableStocks(
      godownId: godownId,
      itemId: itemId,
      search: search,
      proformaInvoiceId: proformaInvoiceId,
      token: token,
    );
  }
}
