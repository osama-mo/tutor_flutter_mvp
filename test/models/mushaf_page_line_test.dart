import 'package:flutter_test/flutter_test.dart';
import 'package:tutor_flutter_mvp/core/models/mushaf_page_line.dart';

void main() {
  group('MushafPageLine.fromMap', () {
    test('handles integer values correctly', () {
      final map = {
        'page_number': 1,
        'line_number': 2,
        'line_type': 'ayah',
        'is_centered': 0,
        'first_word_id': 1,
        'last_word_id': 5,
        'surah_number': 1,
      };

      final line = MushafPageLine.fromMap(map);

      expect(line.pageNumber, 1);
      expect(line.lineNumber, 2);
      expect(line.lineType, 'ayah');
      expect(line.isCentered, false);
      expect(line.firstWordId, 1);
      expect(line.lastWordId, 5);
      expect(line.surahNumber, 1);
    });

    test('handles null values correctly', () {
      final map = {
        'page_number': 1,
        'line_number': 1,
        'line_type': 'surah_name',
        'is_centered': 1,
        'first_word_id': null,
        'last_word_id': null,
        'surah_number': 1,
      };

      final line = MushafPageLine.fromMap(map);

      expect(line.pageNumber, 1);
      expect(line.lineNumber, 1);
      expect(line.lineType, 'surah_name');
      expect(line.isCentered, true);
      expect(line.firstWordId, null);
      expect(line.lastWordId, null);
      expect(line.surahNumber, 1);
    });

    test('handles string numbers correctly (SQLite quirk)', () {
      final map = {
        'page_number': 1,
        'line_number': 2,
        'line_type': 'ayah',
        'is_centered': 0,
        'first_word_id': '1', // String instead of int
        'last_word_id': '5',  // String instead of int
        'surah_number': '1',  // String instead of int
      };

      final line = MushafPageLine.fromMap(map);

      expect(line.pageNumber, 1);
      expect(line.lineNumber, 2);
      expect(line.firstWordId, 1);
      expect(line.lastWordId, 5);
      expect(line.surahNumber, 1);
    });

    test('handles empty strings as null', () {
      final map = {
        'page_number': 1,
        'line_number': 1,
        'line_type': 'basmallah',
        'is_centered': 1,
        'first_word_id': '',
        'last_word_id': '',
        'surah_number': null,
      };

      final line = MushafPageLine.fromMap(map);

      expect(line.firstWordId, null);
      expect(line.lastWordId, null);
      expect(line.surahNumber, null);
    });
  });
}
