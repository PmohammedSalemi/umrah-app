import 'package:flutter_test/flutter_test.dart';
import 'package:umrah_smart_guide/features/geo/geo_rules.dart';

void main() {
  GeoPlace place(String id) => geoPlaces.firstWhere((p) => p.id == id);
  // نقطة شمال المكان بمسافة km
  List<String> due(String id, double km, {double acc = 10, Set<String>? fired}) {
    final p = place(id);
    return dueAlerts(p.lat + km / 111.195, p.lng, acc, fired ?? {})
        .map((e) => e.id)
        .toList();
  }

  test('seven places are defined', () => expect(geoPlaces.length, 7));

  test('miqat radius is 5 km', () {
    for (final id in ['hulayfah', 'juhfah', 'qarn', 'yalamlam', 'dhatirq']) {
      expect(due(id, 4.9), [id]);
      expect(due(id, 5.1), isEmpty);
    }
  });

  test('haram radius is 1 km, once, with accurate fix only', () {
    expect(due('haram', 0.9), ['haram']);
    expect(due('haram', 1.1), isEmpty);
    expect(due('haram', 0.5, fired: {'haram'}), isEmpty);
    expect(due('haram', 0.5, acc: 800), isEmpty);
  });

  test('checks are slower when far', () {
    expect(nextCheckDelay(24.7136, 46.6753, {}), const Duration(minutes: 10));
    final q = place('qarn');
    expect(nextCheckDelay(q.lat, q.lng, {}), const Duration(seconds: 20));
  });
}
