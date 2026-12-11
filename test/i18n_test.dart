import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:postit_note_v2/core/i18n/app_text.dart';
import 'package:postit_note_v2/core/utils/date_utils.dart';

void main() {
  group('translation tables', () {
    test('every key exists in both languages', () {
      expect(AppStrings.missingTranslations, isEmpty);
    });

    test('both languages resolve every key to non-empty text', () {
      for (final locale in const <Locale>[Locale('zh'), Locale('en')]) {
        final strings = AppStrings(locale);
        for (final key in AppText.values) {
          expect(
            strings(key).trim(),
            isNotEmpty,
            reason: '${locale.languageCode} ${key.name}',
          );
        }
      }
    });

    test('languages actually differ', () {
      const zh = AppStrings(Locale('zh'));
      const en = AppStrings(Locale('en'));
      expect(zh(AppText.appTitle), isNot(en(AppText.appTitle)));
      expect(zh(AppText.settingsTitle), '设置');
      expect(en(AppText.settingsTitle), 'Settings');
    });

    test('placeholders are substituted', () {
      const en = AppStrings(Locale('en'));
      expect(
        en(AppText.helloUser, args: <String, String>{'name': 'Ada'}),
        'Hi, Ada!',
      );
    });

    test('unknown language falls back to Chinese', () {
      const strings = AppStrings(Locale('ja'));
      expect(strings.languageCode, 'zh');
      expect(strings(AppText.settingsTitle), '设置');
    });
  });

  group('helpers', () {
    test('greeting follows the hour', () {
      expect(greetingForHour(2), AppText.greetingNight);
      expect(greetingForHour(8), AppText.greetingMorning);
      expect(greetingForHour(12), AppText.greetingNoon);
      expect(greetingForHour(15), AppText.greetingAfternoon);
      expect(greetingForHour(20), AppText.greetingEvening);
      expect(greetingForHour(23), AppText.greetingNight);
    });

    test('decoration ids map to labels, unknown ids fall back', () {
      expect(decorationLabelFor('star'), AppText.decoStar);
      expect(decorationLabelFor('done'), AppText.stampDone);
      expect(decorationLabelFor('nope'), AppText.stampPin);
    });

    test('short dates use the requested language', () {
      final now = DateTime.now().millisecondsSinceEpoch;
      expect(DateUtils.shortDate(now, 'zh'), contains('月'));
      expect(DateUtils.shortDate(now, 'en'), isNot(contains('月')));
    });
  });
}
