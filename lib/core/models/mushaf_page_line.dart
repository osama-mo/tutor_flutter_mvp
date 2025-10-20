import 'package:equatable/equatable.dart';

/// Represents a single line on a Mushaf page
class MushafPageLine extends Equatable {
  final int pageNumber;
  final int lineNumber;
  final String lineType; // 'ayah', 'surah_name', 'basmallah'
  final bool isCentered;
  final int? firstWordId;
  final int? lastWordId;
  final int? surahNumber;

  const MushafPageLine({
    required this.pageNumber,
    required this.lineNumber,
    required this.lineType,
    required this.isCentered,
    this.firstWordId,
    this.lastWordId,
    this.surahNumber,
  });

  factory MushafPageLine.fromMap(Map<String, dynamic> map) {
    return MushafPageLine(
      pageNumber: map['page_number'] as int,
      lineNumber: map['line_number'] as int,
      lineType: map['line_type'] as String,
      isCentered: (map['is_centered'] as int) == 1,
      firstWordId: _parseNullableInt(map['first_word_id']),
      lastWordId: _parseNullableInt(map['last_word_id']),
      surahNumber: _parseNullableInt(map['surah_number']),
    );
  }

  /// Helper method to safely parse nullable int values from database
  /// SQLite can return NULL, int, or string representation of int
  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) {
      if (value.isEmpty) return null;
      return int.tryParse(value);
    }
    return null;
  }

  @override
  List<Object?> get props => [
        pageNumber,
        lineNumber,
        lineType,
        isCentered,
        firstWordId,
        lastWordId,
        surahNumber,
      ];
}
