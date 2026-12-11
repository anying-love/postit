import 'package:flutter_test/flutter_test.dart';
import 'package:postit_note_v2/data/models/note.dart';
import 'package:postit_note_v2/data/models/note_filter.dart';
import 'package:postit_note_v2/data/models/stroke.dart';

void main() {
  group('Note model', () {
    Note build({String title = '', String body = '', String id = 'abc'}) =>
        Note(
          id: id,
          title: title,
          body: body,
          createdAt: 1000,
          updatedAt: 2000,
        );

    test('falls back to first body line when title empty', () {
      final note = build(body: 'first line\nsecond line');
      expect(note.displayTitle, 'first line');
    });

    test('shows default text when both empty', () {
      expect(build().displayTitle, '无标题笔记');
    });

    test('truncates long fallback title', () {
      final note = build(body: 'x' * 40);
      expect(note.displayTitle.length, 25);
      expect(note.displayTitle.endsWith('…'), isTrue);
    });

    test('preview does not repeat title line', () {
      final note = build(title: 'T', body: 'body text');
      expect(note.previewBody, 'body text');
    });

    test('map round trip keeps fields', () {
      final note = build(title: 'T', body: 'B');
      final restored = Note.fromMap(note.toMap());
      expect(restored.id, note.id);
      expect(restored.title, 'T');
      expect(restored.body, 'B');
      expect(restored.createdAt, 1000);
      expect(restored.updatedAt, 2000);
    });

    test('copyWith leaves other fields untouched', () {
      final note = build(title: 'orig');
      final updated = note.copyWith(body: 'new');
      expect(updated.title, 'orig');
      expect(updated.body, 'new');
    });

    test('clearDeletedAt resets recycle timestamp', () {
      final deleted = build().copyWith(isDeleted: true, deletedAt: 123);
      expect(deleted.deletedAt, 123);
      expect(deleted.copyWith(clearDeletedAt: true).deletedAt, isNull);
    });

    test('tilt angle is stable per id and differs across ids', () {
      expect(build(id: 'n1').tiltRadians, build(id: 'n1').tiltRadians);
      expect(build(id: 'n1').tiltRadians, isNot(build(id: 'n2').tiltRadians));
    });

    test('tilt angle stays within 1.6 degrees', () {
      for (var i = 0; i < 200; i++) {
        expect(build(id: 'id-$i').tiltRadians.abs(), lessThan(0.028));
      }
    });
  });

  group('NoteFilter', () {
    test('copyWith can clear category and tag', () {
      const filter = NoteFilter(categoryId: 'study', tagId: 't1');
      final cleared = filter.copyWith(clearCategory: true, clearTag: true);
      expect(cleared.categoryId, isNull);
      expect(cleared.tagId, isNull);
    });

    test('copyWith keeps category when not clearing', () {
      const filter = NoteFilter(categoryId: 'study');
      expect(filter.copyWith(keyword: 'a').categoryId, 'study');
    });
  });

  group('Stroke codec', () {
    test('point list round trips', () {
      final points = <Offset>[
        const Offset(1.5, 2.5),
        const Offset(3, 4),
        const Offset(10.25, 20.75),
      ];
      final decoded = Stroke.decodePoints(Stroke.encodePoints(points));
      expect(decoded.length, 3);
      expect(decoded[0].dx, 1.5);
      expect(decoded[0].dy, 2.5);
      expect(decoded[2].dx, closeTo(10.25, 0.01));
    });

    test('empty list encodes to empty brackets', () {
      expect(Stroke.encodePoints(<Offset>[]), '[]');
      expect(Stroke.decodePoints('[]'), isEmpty);
    });

    test('malformed data yields empty instead of throwing', () {
      expect(Stroke.decodePoints('not-json'), isEmpty);
      expect(Stroke.decodePoints(''), isEmpty);
      expect(Stroke.decodePoints('{"a":1}'), isEmpty);
    });

    test('short items are skipped', () {
      final decoded = Stroke.decodePoints('[[1,2],[3]]');
      expect(decoded.length, 1);
      expect(decoded.first.dx, 1);
    });
  });
}
