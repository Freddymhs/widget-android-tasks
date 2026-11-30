import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';

import '../../../1_domain/repositories/daily_view_repository.dart';
import '../../../1_domain/usecases/daily_view/build_daily_view.dart';

final _logger = Logger('DailyViewCubit');

class DailyViewState {
  final DailyView? view;
  final DateTime? loadedAt;
  final bool loading;
  final bool failed;

  const DailyViewState({
    this.view,
    this.loadedAt,
    this.loading = false,
    this.failed = false,
  });
}

class DailyViewCubit extends Cubit<DailyViewState> {
  final DailyViewRepository repository;
  final DateTime Function() clock;

  DailyViewCubit(this.repository, {this.clock = DateTime.now})
      : super(const DailyViewState());

  Future<void> load() async {
    if (state.loading) return;
    final previous = state;
    emit(
      DailyViewState(
        view: previous.view,
        loadedAt: previous.loadedAt,
        loading: true,
      ),
    );
    try {
      final snapshot = await repository.load();
      final now = clock();
      emit(DailyViewState(view: buildDailyView(snapshot, now), loadedAt: now));
    } catch (error, stack) {
      _logger.severe('No se pudo armar la vista', error, stack);
      emit(
        DailyViewState(
          view: previous.view,
          loadedAt: previous.loadedAt,
          failed: true,
        ),
      );
    }
  }
}
