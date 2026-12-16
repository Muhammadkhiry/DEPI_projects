import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smart_health_app/core/network/api_exception.dart';
import 'package:smart_health_app/features/blood_donation/data/blood_requests_repository.dart';

import '../models/request_details_models.dart';
import 'donor_request_details_state.dart';

class DonorRequestDetailsCubit extends Cubit<DonorRequestDetailsState> {
  final BloodRequestsRepository _repo;

  DonorRequestDetailsCubit(this._repo, {String donorBloodType = 'O-'})
    : super(DonorRequestDetailsState(donorBloodType: donorBloodType));

  int _numericId(String requestId) =>
      int.tryParse(requestId.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  Future<void> load(String requestId) async {
    emit(state.copyWith(status: DonorRequestStatus.loading));
    try {
      final id = _numericId(requestId);
      final results = await Future.wait([
        _repo.getAvailableRequests(),
        _repo.getAcceptedRequests(),
      ]);

      BloodRequestDetails? find(List<BloodRequestDetails> l) {
        for (final r in l) {
          if (_numericId(r.id) == id) return r;
        }
        return null;
      }

      final available = find(results[0]);
      final accepted = find(results[1]);
      final request = available ?? accepted;

      if (request == null) {
        emit(state.copyWith(status: DonorRequestStatus.failure));
        return;
      }
      emit(
        state.copyWith(
          status: DonorRequestStatus.loaded,
          request: request,
          offer: accepted != null
              ? DonorOfferStatus.sent
              : DonorOfferStatus.none,
        ),
      );
    } on ApiException {
      emit(state.copyWith(status: DonorRequestStatus.failure));
    } catch (_) {
      emit(state.copyWith(status: DonorRequestStatus.failure));
    }
  }

  Future<String?> sendOffer() async {
    final req = state.request;
    if (req == null) return 'Request not loaded yet.';
    if (!req.isOpen) return 'This request is no longer open.';
    emit(state.copyWith(isSubmitting: true));
    try {
      await _repo.acceptRequest(_numericId(req.id));
      emit(state.copyWith(isSubmitting: false, offer: DonorOfferStatus.sent));
      return null;
    } on ApiException catch (e) {
      emit(state.copyWith(isSubmitting: false));
      return e.message;
    } catch (_) {
      emit(state.copyWith(isSubmitting: false));
      return 'Something went wrong. Please try again.';
    }
  }

  Future<void> withdrawOffer() async {
    emit(state.copyWith(isSubmitting: true));
    await Future.delayed(const Duration(milliseconds: 300));
    emit(state.copyWith(isSubmitting: false, offer: DonorOfferStatus.none));
  }

  void debugSetOffer(DonorOfferStatus offer) =>
      emit(state.copyWith(offer: offer));
}
