import 'package:equatable/equatable.dart';

/// Represents a single word from the Quran
class QuranWord extends Equatable {
  final int id;
  final String surah;
  final String ayah;
  final String word;
  final String location;
  final String text;

  const QuranWord({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.word,
    required this.location,
    required this.text,
  });

  factory QuranWord.fromJson(Map<String, dynamic> json) {
    return QuranWord(
      id: json['id'] as int,
      surah: json['surah'] as String,
      ayah: json['ayah'] as String,
      word: json['word'] as String,
      location: json['location'] as String,
      text: json['text'] as String,
    );
  }

  @override
  List<Object?> get props => [id, surah, ayah, word, location, text];
}
