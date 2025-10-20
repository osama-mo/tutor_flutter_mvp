import 'package:equatable/equatable.dart';

/// Represents metadata for a Surah
class SurahMetadata extends Equatable {
  final int id;
  final String name;
  final String nameSimple;
  final String nameArabic;
  final int revelationOrder;
  final String revelationPlace;
  final int versesCount;
  final bool bismillahPre;

  const SurahMetadata({
    required this.id,
    required this.name,
    required this.nameSimple,
    required this.nameArabic,
    required this.revelationOrder,
    required this.revelationPlace,
    required this.versesCount,
    required this.bismillahPre,
  });

  factory SurahMetadata.fromJson(Map<String, dynamic> json) {
    return SurahMetadata(
      id: json['id'] as int,
      name: json['name'] as String,
      nameSimple: json['name_simple'] as String,
      nameArabic: json['name_arabic'] as String,
      revelationOrder: json['revelation_order'] as int,
      revelationPlace: json['revelation_place'] as String,
      versesCount: json['verses_count'] as int,
      bismillahPre: json['bismillah_pre'] as bool,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        nameSimple,
        nameArabic,
        revelationOrder,
        revelationPlace,
        versesCount,
        bismillahPre,
      ];
}
