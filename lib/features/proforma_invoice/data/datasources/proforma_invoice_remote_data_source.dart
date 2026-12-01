import 'package:mlf_frontend/core/network/api_client.dart';
import 'package:mlf_frontend/core/network/api_endpoints.dart';
import '../models/proforma_invoice_model.dart';
import '../../../stock_transfer/data/models/available_stock_model.dart';

abstract class ProformaInvoiceRemoteDataSource {
  Future<({List<ProformaInvoiceModel> proformaInvoices, int totalCount, int totalPages, int currentPage})> getProformaInvoices({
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
    String? token,
  });

  Future<ProformaInvoiceModel> getProformaInvoiceById(String id, {String? token});

  Future<ProformaInvoiceModel> createProformaInvoice(Map<String, dynamic> body, {String? token});

  Future<ProformaInvoiceModel> updateProformaInvoice(String id, Map<String, dynamic> body, {String? token});

  Future<void> deleteProformaInvoice(String id, {String? token});

  Future<List<AvailableStockModel>> getAvailableStocks({
    String? godownId,
    String? itemId,
    String? search,
    String? proformaInvoiceId,
    String? token,
  });
}

class ProformaInvoiceRemoteDataSourceImpl implements ProformaInvoiceRemoteDataSource {
  final ApiClient apiClient;

  ProformaInvoiceRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<({List<ProformaInvoiceModel> proformaInvoices, int totalCount, int totalPages, int currentPage})> getProformaInvoices({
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
    String? token,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (search != null && search.isNotEmpty) 'search': search,
      if (partyId != null && partyId.isNotEmpty) 'partyId': partyId,
      if (salesTypeId != null && salesTypeId.isNotEmpty) 'salesTypeId': salesTypeId,
      if (godownId != null && godownId.isNotEmpty) 'godownId': godownId,
      if (fromDate != null && fromDate.isNotEmpty) 'fromDate': fromDate,
      if (toDate != null && toDate.isNotEmpty) 'toDate': toDate,
      if (itemId != null && itemId.isNotEmpty) 'itemId': itemId,
      if (isGstBill != null) 'isGstBill': isGstBill.toString(),
    };

    final response = await apiClient.get(
      ApiEndpoints.getProformaInvoiceList,
      queryParams: queryParams,
      token: token,
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final piList = (data['proformaInvoices'] as List<dynamic>? ?? [])
        .map((e) => ProformaInvoiceModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final pagination = data['pagination'] as Map<String, dynamic>? ?? {};
    final totalCount = (pagination['totalCount'] as num?)?.toInt() ?? piList.length;
    final totalPages = (pagination['totalPages'] as num?)?.toInt() ?? 1;
    final currentPage = (pagination['currentPage'] as num?)?.toInt() ?? page;

    return (
      proformaInvoices: piList,
      totalCount: totalCount,
      totalPages: totalPages,
      currentPage: currentPage,
    );
  }

  @override
  Future<ProformaInvoiceModel> getProformaInvoiceById(String id, {String? token}) async {
    final response = await apiClient.get(
      ApiEndpoints.getProformaInvoiceById(id),
      token: token,
    );
    return ProformaInvoiceModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<ProformaInvoiceModel> createProformaInvoice(Map<String, dynamic> body, {String? token}) async {
    final response = await apiClient.post(
      ApiEndpoints.createProformaInvoice,
      body: body,
      token: token,
    );
    return ProformaInvoiceModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<ProformaInvoiceModel> updateProformaInvoice(String id, Map<String, dynamic> body, {String? token}) async {
    final response = await apiClient.patch(
      ApiEndpoints.updateProformaInvoice(id),
      body: body,
      token: token,
    );
    return ProformaInvoiceModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteProformaInvoice(String id, {String? token}) async {
    await apiClient.delete(
      ApiEndpoints.deleteProformaInvoice(id),
      token: token,
    );
  }

  @override
  Future<List<AvailableStockModel>> getAvailableStocks({
    String? godownId,
    String? itemId,
    String? search,
    String? proformaInvoiceId,
    String? token,
  }) async {
    final queryParams = <String, dynamic>{
      if (godownId != null && godownId.isNotEmpty) 'godownId': godownId,
      if (itemId != null && itemId.isNotEmpty) 'itemId': itemId,
      if (search != null && search.isNotEmpty) 'search': search,
      if (proformaInvoiceId != null && proformaInvoiceId.isNotEmpty) 'proformaInvoiceId': proformaInvoiceId,
    };

    final response = await apiClient.get(
      ApiEndpoints.availableStockForProformaInvoice,
      queryParams: queryParams,
      token: token,
    );

    final list = response['data'] as List<dynamic>? ?? [];
    return list.map((e) => AvailableStockModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
