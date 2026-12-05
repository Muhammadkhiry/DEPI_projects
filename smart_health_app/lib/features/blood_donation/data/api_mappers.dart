

import '../presentation/manager/models/blood_request_model.dart';
import '../presentation/manager/models/request_details_models.dart';

extension UrgencyApi on UrgencyLevel {
  String get apiValue => switch (this) {
        UrgencyLevel.critical => 'EMERGENCY',
        UrgencyLevel.urgent => 'URGENT',
        UrgencyLevel.scheduled => 'PLANNED',
      };
}

UrgencyLevel urgencyFromApi(String? v) => switch (v) {
      'EMERGENCY' => UrgencyLevel.critical,
      'URGENT' => UrgencyLevel.urgent,
      _ => UrgencyLevel.scheduled,
    };

RequestStatus statusFromApi(String? v) => switch (v) {
      'FULFILLED' => RequestStatus.fulfilled,
      'CANCELLED' => RequestStatus.cancelled,
      _ => RequestStatus.active,
    };

int asInt(dynamic v) => v is int ? v : (num.tryParse('$v')?.toInt() ?? 0);

BloodRequestDetails bloodRequestDetailsFromJson(Map<String, dynamic> j) {
  final hospital = (j['hospital'] as Map?)?.cast<String, dynamic>() ?? {};
  final now = DateTime.now();
  return BloodRequestDetails(
    id: '#REQ-${asInt(j['id'])}',
    bloodType: j['blood_type'] as String? ?? '',
    units: asInt(j['no_of_units']),
    unitsSecured: asInt(j['no_of_units_donated']),
    urgency: urgencyFromApi(j['urgency'] as String?),
    hospitalName: hospital['name'] as String? ?? '',
    ward: hospital['address_text'] as String? ?? '',
    phone: '', 
    patientInitials: '—', 
    note: j['notes'] as String? ?? '',
    postedAt: now,
    expiresAt: now.add(const Duration(hours: 24)),
    status: statusFromApi(j['status'] as String?),
  );
}
