import 'package:mlf_frontend/features/auth/data/datasources/auth_local_data_source.dart';
import '../../domain/entities/delivery_challan_entity.dart';
import '../../domain/repositories/delivery_challan_repository.dart';
import '../datasources/delivery_challan_remote_data_source.dart';

class DeliveryChallanRepositoryImpl implements DeliveryChallanRepository {
  final DeliveryChallanRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  DeliveryChallanRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  Future<String?> _getToken() async {
    return await localDataSource.getToken();
  }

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
  }) async {
    final token = await _getToken();
    return await remoteDataSource.getDeliveryChallans(
      type: type,
      page: page,
      limit: limit,
      search: search,
      godownId: godownId,
      fromDate: fromDate,
      toDate: toDate,
      isGst: isGst,
      token: token,
    );
  }

  @override
  Future<DeliveryChallanEntity> getDeliveryChallanById(String id) async {
    final token = await _getToken();
    return await remoteDataSource.getDeliveryChallanById(id, token: token);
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
    final token = await _getToken();

    final docNum = (programNumber != null && programNumber.trim().isNotEmpty)
        ? programNumber.trim()
        : (dcNumber != null && dcNumber.trim().isNotEmpty ? dcNumber.trim() : null);

    final body = {
      if (type != null) 'type': type.value,
      if (companyGodownId != null && companyGodownId.trim().isNotEmpty) 'companyGodownId': companyGodownId.trim(),
      if (docNum != null) 'programNumber': docNum,
      if (docNum != null) 'dcNumber': docNum,
      'date': '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}',
      'isGst': isGst,
      if (consignor != null) 'consignor': consignor.toJson(),
      if (consignee != null) 'consignee': consignee.toJson(),
      'items': (items ?? []).map((it) => it.toJson()).toList(),
      if (knittingDetails != null) 'knittingDetails': knittingDetails.toJson(),
      if (knittingSettings != null) 'knittingSettings': knittingSettings.map((s) => s.toJson()).toList(),
      if (vehicleNo != null && vehicleNo.trim().isNotEmpty) 'vehicleNo': vehicleNo.trim(),
      if (narration != null && narration.trim().isNotEmpty) 'narration': narration.trim(),
    };

    return await remoteDataSource.createDeliveryChallan(body, token: token);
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
    final token = await _getToken();

    final docNum = (programNumber != null && programNumber.trim().isNotEmpty)
        ? programNumber.trim()
        : (dcNumber != null && dcNumber.trim().isNotEmpty ? dcNumber.trim() : null);

    final body = <String, dynamic>{
      if (type != null) 'type': type.value,
      if (companyGodownId != null && companyGodownId.trim().isNotEmpty) 'companyGodownId': companyGodownId.trim(),
      if (docNum != null) 'programNumber': docNum,
      if (docNum != null) 'dcNumber': docNum,
      if (date != null) 'date': '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}',
      if (isGst != null) 'isGst': isGst,
      if (consignor != null) 'consignor': consignor.toJson(),
      if (consignee != null) 'consignee': consignee.toJson(),
      if (items != null) 'items': items.map((it) => it.toJson()).toList(),
      if (knittingDetails != null) 'knittingDetails': knittingDetails.toJson(),
      if (knittingSettings != null) 'knittingSettings': knittingSettings.map((s) => s.toJson()).toList(),
      if (vehicleNo != null) 'vehicleNo': vehicleNo.trim(),
      if (narration != null) 'narration': narration.trim(),
    };

    return await remoteDataSource.updateDeliveryChallan(id, body, token: token);
  }

  @override
  Future<void> deleteDeliveryChallan(String id) async {
    final token = await _getToken();
    await remoteDataSource.deleteDeliveryChallan(id, token: token);
  }
}

typedef ProcessProgramRepositoryImpl = DeliveryChallanRepositoryImpl;
