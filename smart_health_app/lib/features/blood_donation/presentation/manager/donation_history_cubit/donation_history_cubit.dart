import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/api_exception.dart';
import '../../../data/donations_repository.dart';
import '../models/donor_models.dart';
import 'donation_history_state.dart';

class DonationHistoryCubit extends Cubit<DonationHistoryState> {
  final DonationsRepository _repo;

  DonationHistoryCubit(this._repo)
    : super(
        const DonationHistoryState(donorName: 'Sarah Jenkins', bloodType: 'O-'),
      );

  Future<void> load() async {
    emit(state.copyWith(status: DonationHistoryStatus.loading));
    try {
      final records = await _repo.getHistory();
      emit(
        state.copyWith(
          status: DonationHistoryStatus.loaded,
          records: _sorted(records),
        ),
      );
    } on ApiException {
      emit(state.copyWith(status: DonationHistoryStatus.failure));
    } catch (_) {
      emit(state.copyWith(status: DonationHistoryStatus.failure));
    }
  }

  void addSelfReported({required DateTime date, required String location}) {
    final record = DonationRecordModel(
      id: 'local-${DateTime.now().microsecondsSinceEpoch}',
      date: date,
      location: location.trim().isEmpty
          ? 'Unspecified location'
          : location.trim(),
      volumeMl: 450,
      status: DonationStatus.selfReported,
      note: 'Manually entered by ${state.donorName} · Pending facility audit',
    );
    emit(state.copyWith(records: _sorted([...state.records, record])));
  }

  List<DonationRecordModel> _sorted(List<DonationRecordModel> list) =>
      [...list]..sort((a, b) => b.date.compareTo(a.date));
}
