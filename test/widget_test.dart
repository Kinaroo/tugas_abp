import 'package:flutter_test/flutter_test.dart';
import 'package:tugas_abp/core/utils/haversine.dart';

void main() {
  group('haversineMeters', () {
    test('returns 0 for identical points', () {
      expect(haversineMeters(-6.2, 106.8, -6.2, 106.8), closeTo(0, 0.001));
    });

    test('matches known reference: Jakarta to Bandung (~120 km)', () {
      final d = haversineMeters(-6.2088, 106.8456, -6.9175, 107.6191);
      expect(d, greaterThan(115000));
      expect(d, lessThan(125000));
    });

    test('reports >500m for a point ~700m away', () {
      final d = haversineMeters(0, 0, 0.0063, 0);
      expect(d, greaterThan(500));
      expect(d, lessThan(800));
    });

    test('reports <500m for a point ~250m away', () {
      final d = haversineMeters(0, 0, 0.00225, 0);
      expect(d, lessThan(500));
      expect(d, greaterThan(100));
    });
  });
}
