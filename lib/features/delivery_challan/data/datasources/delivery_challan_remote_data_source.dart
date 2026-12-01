import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/delivery_challan_entity.dart';
import '../models/delivery_challan_model.dart';

abstract class DeliveryChallanRemoteDataSource {
  Future<DeliveryChallanListResultEntity> getDeliveryChallans({
    String? type,
    int page = 1,
    int limit = 20,
    String? search,
    String? godownId,
    String? fromDate,
    String? toDate,
    bool? isGst,
    String? itemId,
    String? token,
  });

  Future<DeliveryChallanModel> getDeliveryChallanById(String id, {String? token});
  Future<DeliveryChallanModel> createDeliveryChallan(Map<String, dynamic> body, {String? token});
  Future<DeliveryChallanModel> updateDeliveryChallan(String id, Map<String, dynamic> body, {String? token});
  Future<void> deleteDeliveryChallan(String id, {String? token});
}

typedef ProcessProgramRemoteDataSource = DeliveryChallanRemoteDataSource;

class DeliveryChallanRemoteDataSourceImpl implements DeliveryChallanRemoteDataSource {
  final ApiClient apiClient;

  DeliveryChallanRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<DeliveryChallanListResultEntity> getDeliveryChallans({
    String? type,
    int page = 1,
    int limit = 20,
    String? search,
    String? godownId,
    String? fromDate,
    String? toDate,
    bool? isGst,
    String? itemId,
    String? token,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'limit': limit,
      if (type != null && type.isNotEmpty) 'type': type,
      if (search != null && search.isNotEmpty) 'search': search,
      if (godownId != null && godownId.isNotEmpty) 'godownId': godownId,
      if (fromDate != null && fromDate.isNotEmpty) 'fromDate': fromDate,
      if (toDate != null && toDate.isNotEmpty) 'toDate': toDate,
      if (isGst != null) 'isGst': isGst.toString(),
      if (itemId != null && itemId.isNotEmpty) 'itemId': itemId,
    };

    final response = await apiClient.get(
      ApiEndpoints.getProcessProgramList,
      queryParams: queryParams,
      token: token,
    );

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final rawChallans = (data['programs'] as List?) ?? (data['challans'] as List?) ?? [];
    final challans = rawChallans
        .map((e) => DeliveryChallanModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final totalCount = (data['totalCount'] as num?)?.toInt() ?? challans.length;
    final totalPages = (data['totalPages'] as num?)?.toInt() ?? 1;
    final currentPage = (data['currentPage'] as num?)?.toInt() ?? page;

    return DeliveryChallanListResultEntity(
      challans: challans,
      pagination: DeliveryChallanPaginationEntity(
        currentPage: currentPage,
        totalPages: totalPages,
        totalCount: totalCount,
        limit: limit,
      ),
    );
  }

  @override
  Future<DeliveryChallanModel> getDeliveryChallanById(String id, {String? token}) async {
    final response = await apiClient.get(
      ApiEndpoints.getProcessProgramById(id),
      token: token,
    );
    return DeliveryChallanModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<DeliveryChallanModel> createDeliveryChallan(Map<String, dynamic> body, {String? token}) async {
    final response = await apiClient.post(
      ApiEndpoints.createProcessProgram,
      body: body,
      token: token,
    );
    return DeliveryChallanModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<DeliveryChallanModel> updateDeliveryChallan(String id, Map<String, dynamic> body, {String? token}) async {
    final response = await apiClient.put(
      ApiEndpoints.updateProcessProgram(id),
      body: body,
      token: token,
    );
    return DeliveryChallanModel.fromJson(response['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> deleteDeliveryChallan(String id, {String? token}) async {
    await apiClient.delete(
      ApiEndpoints.deleteProcessProgram(id),
      token: token,
    );
  }
}

typedef ProcessProgramRemoteDataSourceImpl = DeliveryChallanRemoteDataSourceImpl;
