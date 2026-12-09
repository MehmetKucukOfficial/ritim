import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/date_utils.dart';
import '../data/habit_repository.dart';
import '../domain/habit.dart';
import 'habits_event.dart';
import 'habits_state.dart';

export 'habits_event.dart';
export 'habits_state.dart';

class HabitsBloc extends Bloc<HabitsEvent, HabitsState> {
  HabitsBloc({
    required HabitRepository repository,
    DateTime Function()? clock,
  })  : _repository = repository,
        _clock = clock ?? DateTime.now,
        super(const HabitsState()) {
    // Tüm olaylar tek bir kuyrukta sırayla işlenir: "yükle" bitmeden gelen
    // bir "ekle" olayı, yüklenen listeyle yarışıp kaybolmaz.
    on<HabitsEvent>(_onEvent, transformer: sequential());
  }

  final HabitRepository _repository;
  final DateTime Function() _clock;
  int _idSequence = 0;

  /// Uygulamanın "bugün" kabul ettiği gün. Testlerde saat enjekte edilir.
  DateTime today() => dateOnly(_clock());

  Future<void> _onEvent(HabitsEvent event, Emitter<HabitsState> emit) =>
      switch (event) {
        HabitsStarted() => _load(emit),
        final HabitAdded e => _add(e, emit),
        final HabitEdited e => _edit(e, emit),
        final HabitDeleted e => _delete(e, emit),
        final HabitToggled e => _toggle(e, emit),
      };

  Future<void> _load(Emitter<HabitsState> emit) async {
    // Başlangıç durumu zaten "loading"; yalnızca hatadan sonra yeniden
    // denerken yayınlanır. (Bloc ilk emit'i eşit olsa bile yayınlar.)
    if (state.status != HabitsStatus.loading) {
      emit(state.copyWith(status: HabitsStatus.loading));
    }
    try {
      final habits = await _repository.load();
      emit(HabitsState(status: HabitsStatus.ready, habits: habits));
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(state.copyWith(status: HabitsStatus.failure));
    }
  }

  Future<void> _add(HabitAdded event, Emitter<HabitsState> emit) {
    final now = _clock();
    final habit = Habit(
      id: '${now.microsecondsSinceEpoch}-${_idSequence++}',
      name: event.name.trim(),
      emoji: event.emoji,
      colorValue: event.colorValue,
      createdAt: now,
    );
    return _commit([...state.habits, habit], emit);
  }

  Future<void> _edit(HabitEdited event, Emitter<HabitsState> emit) =>
      _commit(
        [
          for (final h in state.habits)
            h.id == event.id
                ? h.copyWith(
                    name: event.name.trim(),
                    emoji: event.emoji,
                    colorValue: event.colorValue,
                  )
                : h,
        ],
        emit,
      );

  Future<void> _delete(HabitDeleted event, Emitter<HabitsState> emit) =>
      _commit(state.habits.where((h) => h.id != event.id).toList(), emit);

  Future<void> _toggle(HabitToggled event, Emitter<HabitsState> emit) {
    final day = event.day ?? today();
    // Gelecekteki bir gün işaretlenemez.
    if (dateOnly(day).isAfter(today())) return Future.value();
    return _commit(
      [
        for (final h in state.habits) h.id == event.id ? h.toggled(day) : h,
      ],
      emit,
    );
  }

  /// Arayüzü hemen günceller (iyimser güncelleme), sonra diske yazar.
  Future<void> _commit(List<Habit> habits, Emitter<HabitsState> emit) async {
    emit(HabitsState(status: HabitsStatus.ready, habits: habits));
    try {
      await _repository.save(habits);
    } catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }
}
