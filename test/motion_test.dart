import 'package:bolt/data/how_video.dart';
import 'package:bolt/data/motion.dart';
import 'package:bolt/data/seed/exercises.dart';
import 'package:bolt/data/seed/motions.dart';
import 'package:bolt/l10n/l10n.dart';
import 'package:bolt/l10n/sr.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  tearDown(() => appLang = AppLang.en);

  test('every exercise has a drawing that plays all the way through', () {
    expect(kMotions.keys.toSet(), kExerciseByName.keys.toSet());
    for (final MapEntry(key: name, value: m) in kMotions.entries) {
      for (var i = 0; i <= m.steps * 10; i++) {
        for (final p in m.at(i / 10).values) {
          expect(p.x.isFinite && p.y.isFinite, isTrue, reason: '$name at ${i / 10}');
        }
      }
    }
    for (final s in Seen.values) {
      expect(kSr, contains(s.label));
    }
  });

  test('planted feet stay put while the body moves', () {
    final squat = kMotions['Back Squat']!;
    for (var i = 0; i <= 20; i++) {
      final foot = squat.at(i / 10)[J.foot]!;
      expect(foot.x, closeTo(0, .1));
      expect(foot.y, closeTo(6, .1));
    }
  });

  test('every exercise has a video search in the app language', () {
    for (final lang in AppLang.values) {
      appLang = lang;
      for (final e in kExercises) {
        final u = howVideo(e.name);
        expect(u.host, 'www.youtube.com');
        expect(u.queryParameters['search_query'], isNotEmpty);
      }
    }
    appLang = AppLang.en;
    expect(howVideo('DB Flye').queryParameters['search_query'], 'Dumbbell Flye exercise proper form');
    appLang = AppLang.sr;
    expect(howVideo('DB Flye').queryParameters['search_query'], 'Razvlačenje bučicama vežba pravilna tehnika');
  });
}
