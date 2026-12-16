import '../../../core/network/api_client.dart';
import '../presentation/manager/models/donor_models.dart';
import 'api_mappers.dart';

class DonationsRepository {
  final ApiClient _api;
  DonationsRepository(this._api);

  Future<List<DonationRecordModel>> getHistory() async {
    final res = await _api.get('donations/history');
    final list = (res as Map)['data'] as List;
    return list
        .map((e) => _fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  DonationRecordModel _fromJson(Map<String, dynamic> j) {
    final request = (j['blood_request'] as Map?)?.cast<String, dynamic>() ?? {};
    final hospital =
        (request['hospital'] as Map?)?.cast<String, dynamic>() ?? {};
    final units = asInt(j['no_of_units_donated']);

    return DonationRecordModel(
      id: '${asInt(j['id'])}',
      date:
          DateTime.tryParse('${j['donated_at']}')?.toLocal() ?? DateTime.now(),
      location: hospital['name'] as String? ?? 'Unknown hospital',
      volumeMl: units * 450,

      status: DonationStatus.confirmed,
      note: 'Logged via Smart Health request #REQ-${asInt(request['id'])}',
    );
  }
}
