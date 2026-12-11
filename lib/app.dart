import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/i18n/app_text.dart';
import 'core/theme/app_theme.dart';
import 'data/db/app_database.dart';
import 'data/models/app_settings.dart';
import 'features/shell/root_shell.dart';
import 'providers/app_providers.dart';
import 'providers/settings_providers.dart';

/// 应用根组件。
///
/// 主题跟随用户选择的“场景氛围”，语言跟随用户选择的 UI 语言。
class PostItApp extends ConsumerWidget {
  const PostItApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value ?? const AppSettings();
    final scene = ThemeScene.fromId(settings.themeSceneId);

    return MaterialApp(
      onGenerateTitle: (context) => context.t(AppText.appTitle),
      locale: Locale(settings.language),
      supportedLocales: const <Locale>[Locale('zh'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        AppStrings.delegate,
      ],
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(scene),
      home: const RootShell(),
    );
  }
}

/// 应用入口。
///
/// 启动流程：
/// 1. 绑定 Flutter 框架
/// 2. 打开（或创建）SQLite 数据库
/// 3. 以 overrideWithValue 注入，Provider 体系才能拿到实例
/// 4. 预加载设置，避免首屏闪烁
Future<void> bootstrapPostIt() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = await AppDatabase.open();

  runApp(
    ProviderScope(
      overrides: [databaseProvider.overrideWithValue(database)],
      child: const _Bootstrap(),
    ),
  );
}

/// 启动闸门：等首屏设置就绪后再进入主界面。
class _Bootstrap extends ConsumerWidget {
  const _Bootstrap();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(settingsProvider);
    return const PostItApp();
  }
}
