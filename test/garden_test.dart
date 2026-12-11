import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:postit_note_v2/core/i18n/app_text.dart';
import 'package:postit_note_v2/data/models/mood.dart';
import 'package:postit_note_v2/data/models/tag.dart';
import 'package:postit_note_v2/features/garden/garden_page.dart';
import 'package:postit_note_v2/features/garden/garden_widgets.dart';
import 'package:postit_note_v2/features/garden/tag_constellation.dart';
import 'package:postit_note_v2/providers/app_providers.dart';
import 'package:postit_note_v2/providers/mood_providers.dart';
import 'package:postit_note_v2/providers/note_providers.dart';
import 'package:postit_note_v2/providers/tag_providers.dart';

import 'fakes.dart';

void main() {
  group('mood day keys', () {
    test('round trip', () {
      final day = DateTime(2026, 1, 5);
      expect(dayKey(day), '2026-01-05');
      expect(parseDayKey('2026-01-05'), day);
    });

    test('bad keys parse to null instead of throwing', () {
      expect(parseDayKey('nope'), isNull);
      expect(parseDayKey('2026-01'), isNull);
      expect(Mood.tryFromId('nope'), isNull);
      expect(Mood.tryFromId('happy'), Mood.happy);
    });
  });

  group('month label', () {
    test('follows the language', () {
      final month = DateTime(2026, 12);
      expect(monthLabel(month, 'zh'), '2026年12月');
      expect(monthLabel(month, 'en'), 'December 2026');
    });
  });

  group('tag constellation layout', () {
    final tags = <Tag>[
      for (var i = 0; i < 6; i++) Tag(id: 't$i', name: '标签$i', createdAt: 0),
    ];
    const size = Size(320, 240);

    test('empty input stays empty', () {
      expect(
        layoutTagBubbles(
          tags: const <Tag>[],
          usage: const <String, int>{},
          size: size,
          colorIndexOf: (_) => 0,
        ),
        isEmpty,
      );
    });

    test('is deterministic', () {
      List<TagBubble> run() => layoutTagBubbles(
        tags: tags,
        usage: const <String, int>{'t0': 8, 't1': 2},
        size: size,
        colorIndexOf: (_) => 0,
      );
      final a = run();
      final b = run();
      for (var i = 0; i < a.length; i++) {
        expect(a[i].center, b[i].center);
      }
    });

    test('bubbles stay inside the canvas', () {
      final bubbles = layoutTagBubbles(
        tags: tags,
        usage: const <String, int>{'t0': 9, 't1': 4},
        size: size,
        colorIndexOf: (_) => 0,
      );
      for (final bubble in bubbles) {
        expect(bubble.center.dx - bubble.radius, greaterThanOrEqualTo(-0.01));
        expect(
          bubble.center.dx + bubble.radius,
          lessThanOrEqualTo(size.width + 0.01),
        );
        expect(bubble.center.dy - bubble.radius, greaterThanOrEqualTo(-0.01));
        expect(
          bubble.center.dy + bubble.radius,
          lessThanOrEqualTo(size.height + 0.01),
        );
      }
    });

    test('bubbles do not overlap after relaxation', () {
      final bubbles = layoutTagBubbles(
        tags: tags,
        usage: const <String, int>{'t0': 9, 't1': 4, 't2': 1},
        size: size,
        colorIndexOf: (_) => 0,
      );
      for (var i = 0; i < bubbles.length; i++) {
        for (var j = i + 1; j < bubbles.length; j++) {
          final distance = (bubbles[i].center - bubbles[j].center).distance;
          expect(
            distance,
            greaterThanOrEqualTo(bubbles[i].radius + bubbles[j].radius - 0.5),
            reason: '${bubbles[i].tagId} 与 ${bubbles[j].tagId} 重叠',
          );
        }
      }
    });

    test('more usage means a bigger bubble', () {
      final bubbles = layoutTagBubbles(
        tags: tags,
        usage: const <String, int>{'t0': 100, 't1': 1},
        size: size,
        colorIndexOf: (_) => 0,
      );
      final big = bubbles.firstWhere((b) => b.tagId == 't0');
      final small = bubbles.firstWhere((b) => b.tagId == 't1');
      expect(big.radius, greaterThan(small.radius));
    });
  });

  group('garden page', () {
    testWidgets('renders the three sections in Chinese', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            noteRepositoryProvider.overrideWithValue(InMemoryNoteRepository()),
            tagRepositoryProvider.overrideWithValue(InMemoryTagRepository()),
            mediaRepositoryProvider.overrideWithValue(
              InMemoryMediaRepository(),
            ),
            moodRepositoryProvider.overrideWithValue(InMemoryMoodRepository()),
          ],
          child: MaterialApp(
            locale: const Locale('zh'),
            supportedLocales: const <Locale>[Locale('zh'), Locale('en')],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              AppStrings.delegate,
            ],
            home: const GardenPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('标签星图'), findsOneWidget);
      expect(find.text('心情日历'), findsOneWidget);
      expect(find.text('今天'), findsOneWidget);

      // 每月回顾在首屏之下，滚到底再断言。
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(find.text('每月回顾'), findsOneWidget);
    });
  });
}
