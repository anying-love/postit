import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:postit_note_v2/core/i18n/app_text.dart';
import 'package:postit_note_v2/data/models/note.dart';
import 'package:postit_note_v2/data/models/note_decoration.dart';
import 'package:postit_note_v2/features/editor/decoration_picker.dart';

void main() {
  group('NoteDecoration codec', () {
    test('round trips a list', () {
      const source = <NoteDecoration>[
        NoteDecoration(kind: DecorationKind.star, slot: DecorationSlot.topLeft),
        NoteDecoration(
          kind: DecorationKind.done,
          slot: DecorationSlot.bottomRight,
        ),
      ];
      final decoded = NoteDecoration.decodeList(
        NoteDecoration.encodeList(source),
      );
      expect(decoded, source);
    });

    test('empty and null decode to an empty list', () {
      expect(NoteDecoration.decodeList(null), isEmpty);
      expect(NoteDecoration.decodeList(''), isEmpty);
      expect(NoteDecoration.decodeList('[]'), isEmpty);
    });

    test('malformed json never throws', () {
      expect(NoteDecoration.decodeList('not-json'), isEmpty);
      expect(NoteDecoration.decodeList('{"a":1}'), isEmpty);
      expect(NoteDecoration.decodeList('[1,2,3]'), isEmpty);
    });

    test('unknown kinds are dropped, known ones survive', () {
      final decoded = NoteDecoration.decodeList(
        '[{"kind":"future-sticker","slot":"topLeft"},'
        '{"kind":"flower","slot":"bottomCenter"}]',
      );
      expect(decoded.length, 1);
      expect(decoded.single.kind, DecorationKind.flower);
      expect(decoded.single.slot, DecorationSlot.bottomCenter);
    });

    test('unknown slot falls back instead of failing', () {
      final decoded = NoteDecoration.decodeList(
        '[{"kind":"star","slot":"nowhere"}]',
      );
      expect(decoded.single.slot, DecorationSlot.topRight);
    });
  });

  group('Note carries decorations', () {
    Note build({List<NoteDecoration> decorations = const <NoteDecoration>[]}) =>
        Note(id: 'n1', decorations: decorations, createdAt: 1, updatedAt: 2);

    test('map round trip keeps decorations', () {
      final note = build(
        decorations: const <NoteDecoration>[
          NoteDecoration(kind: DecorationKind.idea),
        ],
      );
      final restored = Note.fromMap(note.toMap());
      expect(restored.decorations, note.decorations);
    });

    test('copyWith replaces decorations only when asked', () {
      final note = build(
        decorations: const <NoteDecoration>[
          NoteDecoration(kind: DecorationKind.heart),
        ],
      );
      expect(note.copyWith(title: 't').decorations, note.decorations);
      expect(
        note.copyWith(decorations: const <NoteDecoration>[]).decorations,
        isEmpty,
      );
    });
  });

  group('decoration picker', () {
    testWidgets('adds a stamp and returns it on done', (tester) async {
      List<NoteDecoration>? result;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: const <Locale>[Locale('zh'), Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            AppStrings.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showDecorationPicker(
                    context,
                    const <NoteDecoration>[],
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('贴纸与印章'), findsOneWidget);

      // 印章预览和标签都写着“已完成”，点最后一个是选项标签。
      await tester.tap(find.text('已完成').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();

      expect(result, isNotNull);
      expect(result!.single.kind, DecorationKind.done);
    });

    testWidgets('tapping a selected kind removes it again', (tester) async {
      List<NoteDecoration>? result;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: const <Locale>[Locale('zh'), Locale('en')],
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            AppStrings.delegate,
          ],
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showDecorationPicker(
                    context,
                    const <NoteDecoration>[
                      NoteDecoration(kind: DecorationKind.star),
                    ],
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('1/6'), findsOneWidget);

      await tester.tap(find.text('星星'));
      await tester.pumpAndSettle();
      expect(find.text('0/6'), findsOneWidget);

      await tester.tap(find.text('完成'));
      await tester.pumpAndSettle();
      expect(result, isEmpty);
    });
  });
}
