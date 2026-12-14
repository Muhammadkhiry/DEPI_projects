import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_health_app/core/network/api_exception.dart';
import 'package:smart_health_app/features/blood_donation/data/blood_requests_repository.dart';

import '../models/blood_request_model.dart';
import 'request_blood_state.dart';

class RequestBloodCubit extends Cubit<RequestBloodState> {
  final BloodRequestsRepository _repo;

  RequestBloodCubit(this._repo) : super(const RequestBloodState());

  static const int minUnits = 1;
  static const int maxUnits = 10;

  static const double _defaultLat = 30.0444;
  static const double _defaultLng = 31.2357;

  void selectBloodType(String type) =>
      emit(state.copyWith(bloodType: type, showStep1Errors: false));

  void setUnits(int units) =>
      emit(state.copyWith(units: units.clamp(minUnits, maxUnits)));

  void incrementUnits() => setUnits(state.units + 1);
  void decrementUnits() => setUnits(state.units - 1);

  void selectUrgency(UrgencyLevel level) =>
      emit(state.copyWith(urgency: level));

  bool goToStep2() {
    if (!state.isStep1Valid) {
      emit(state.copyWith(showStep1Errors: true));
      return false;
    }
    emit(state.copyWith(step: 2));
    return true;
  }

  void previousStep() {
    if (state.step > 1) emit(state.copyWith(step: state.step - 1));
  }

  void patientInitialsChanged(String v) =>
      emit(state.copyWith(patientInitials: v));
  void hospitalChanged(String v) => emit(state.copyWith(hospitalName: v));
  void wardChanged(String v) => emit(state.copyWith(ward: v));
  void phoneChanged(String v) => emit(state.copyWith(phone: v));
  void notesChanged(String v) => emit(state.copyWith(notes: v));

  Future<void> submit() async {
    emit(state.copyWith(status: RequestBloodStatus.submitting));
    try {
      final request = await _repo.createRequest(
        bloodType: state.bloodType!,
        units: state.units,
        urgency: state.urgency,
        hospitalName: state.hospitalName.trim(),
        ward: state.ward.trim(),
        phone: state.phone.trim(),
        patientInitials: state.patientInitials.trim().toUpperCase(),
        notes: state.notes.trim(),
        latitude: _defaultLat,
        longitude: _defaultLng,
      );
      emit(
        state.copyWith(status: RequestBloodStatus.success, request: request),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: RequestBloodStatus.failure,
          errorMessage: e.message,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: RequestBloodStatus.failure,
          errorMessage: 'Something went wrong. Please try again.',
        ),
      );
    }
  }
}
