import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health_app/features/medical_records/data/services/record_parser.dart';

void main() {
  final parser = RecordParser();

  group('RecordParser', () {
    test('detects prescription category', () {
      expect(parser.parseCategory('Prescription for medicine'), 'Prescription');
    });

    test('detects lab result category', () {
      expect(parser.parseCategory('Blood test results'), 'Lab Result');
    });

    test('detects radiology category', () {
      expect(parser.parseCategory('X-ray report'), 'Radiology');
    });

    test('returns Other for unknown category', () {
      expect(parser.parseCategory('Some document'), 'Other');
    });

    test('extracts date', () {
      expect(parser.parseDate('Date: 12/05/2026'), '12/05/2026');
    });

    test('extracts doctor name', () {
      expect(parser.parseDoctor('Doctor Ahmed Hassan'), 'Ahmed Hassan');
    });

    test('extracts amount', () {
      expect(parser.parseAmount('Total: EGP 1,250.50'), 1250.50);
    });

    test('returns null when amount is missing', () {
      expect(parser.parseAmount('No amount here'), isNull);
    });
  });
}
