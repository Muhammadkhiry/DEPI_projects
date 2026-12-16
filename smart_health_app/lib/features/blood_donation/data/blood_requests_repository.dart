import '../../../core/network/api_client.dart';
import '../presentation/manager/models/blood_request_model.dart';
import '../presentation/manager/models/request_details_models.dart';
import 'api_mappers.dart';

class BloodRequestsRepository {
  final ApiClient _api;
  BloodRequestsRepository(this._api);

  /// POST blood-requests
  Future<BloodRequestModel> createRequest({
    required String bloodType,
    required int units,
    required UrgencyLevel urgency,
    required String hospitalName,
    required String ward,
    required String phone,
    required String patientInitials,
    required String notes,
    required double latitude,
    required double longitude,
  }) async {
    final res = await _api.post(
      'blood-requests',
      body: {
        'blood_type': bloodType,
        'no_of_units': units,
        'urgency': urgency.apiValue,
        if (notes.isNotEmpty) 'notes': notes,
        'hospital': {
          'name': hospitalName,
          'latitude': latitude,
          'longitude': longitude,

          'address_text': ward.isNotEmpty ? ward : hospitalName,
        },
      },
    );

    final data = (res as Map)['data'] as Map;

    return BloodRequestModel(
      requestId: '#REQ-${asInt(data['id'])}',
      bloodType: data['blood_type'] as String? ?? bloodType,
      units: asInt(data['no_of_units']),
      urgency: urgency,
      patientInitials: patientInitials,
      hospitalName: hospitalName,
      ward: ward,
      phone: phone,
      notes: notes,
    );
  }

  Future<List<BloodRequestDetails>> getAvailableRequests({String? show}) async {
    final res = await _api.get(
      'blood-requests',
      query: {if (show != null) 'show': show},
    );
    return _list(res);
  }

  Future<List<BloodRequestDetails>> getAcceptedRequests() async {
    final res = await _api.get('responses/accepted');
    return _list(res);
  }

  Future<void> acceptRequest(int id) => _api.post('blood-requests/$id/accept');

  Future<void> rejectRequest(int id) => _api.post('blood-requests/$id/reject');

  Future<void> donate(int id, {int units = 1}) => _api.post(
    'blood-requests/$id/donate',
    body: {'no_of_units_donated': units},
  );

  List<BloodRequestDetails> _list(dynamic res) {
    final list = (res as Map)['data'] as List;
    return list
        .map(
          (e) =>
              bloodRequestDetailsFromJson(Map<String, dynamic>.from(e as Map)),
        )
        .toList();
  }
}
