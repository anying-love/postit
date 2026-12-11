import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/mood.dart';
import '../data/repositories/impl/sqflite_mood_repository.dart';
import '../data/repositories/mood_repository.dart';
import 'app_providers.dart';

final moodRepositoryProvider = Provider<MoodRepository>(
  (ref) => SqfliteMoodRepository(ref.watch(databaseProvider)),
);

/// 每日心情，键为 `yyyy-MM-dd`。
class MoodNotifier extends AsyncNotifier<Map<String, Mood>> {
  @override
  Future<Map<String, Mood>> build() => ref.watch(moodRepositoryProvider).all();

  Future<void> setMood(DateTime day, Mood mood) async {
    await ref.read(moodRepositoryProvider).set(dayKey(day), mood);
    final next = <String, Mood>{...?state.value};
    next[dayKey(day)] = mood;
    state = AsyncData(next);
  }

  Future<void> clearMood(DateTime day) async {
    await ref.read(moodRepositoryProvider).clear(dayKey(day));
    final next = <String, Mood>{...?state.value}..remove(dayKey(day));
    state = AsyncData(next);
  }
}

final moodProvider = AsyncNotifierProvider<MoodNotifier, Map<String, Mood>>(
  MoodNotifier.new,
);
