import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_constants.dart';
import '../data/models/app_settings.dart';
import '../data/repositories/impl/sqflite_settings_repository.dart';
import '../data/repositories/settings_repository.dart';
import 'app_providers.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SqfliteSettingsRepository(ref.watch(databaseProvider)),
);

/// 全局设置。
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() {
    final repo = ref.watch(settingsRepositoryProvider);
    return repo.load();
  }

  Future<void> _update(String key, Object? value) async {
    final repo = ref.read(settingsRepositoryProvider);
    await repo.set(key, value);
    state = AsyncData(await repo.load());
  }

  Future<void> setNickname(String value) => _update(
    SettingsKeys.nickname,
    value.trim().isEmpty ? null : value.trim(),
  );

  Future<void> setSignature(String value) => _update(
    SettingsKeys.signature,
    value.trim().isEmpty ? null : value.trim(),
  );

  Future<void> setThemeScene(ThemeScene scene) =>
      _update(SettingsKeys.themeScene, scene.id);

  Future<void> setDefaultPaperColor(int index) =>
      _update(SettingsKeys.defaultPaperColor, index);

  Future<void> setDefaultFont(String family) =>
      _update(SettingsKeys.defaultFont, family);

  Future<void> setEditorFont(String family) =>
      _update(SettingsKeys.editorFont, family);
}

final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
