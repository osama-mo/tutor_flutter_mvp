import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/mushaf_page_line.dart';
import '../models/quran_word.dart';
import '../models/surah_metadata.dart';

/// Service for accessing Mushaf layout data
class MushafService {
  Database? _database;
  Map<String, QuranWord>? _wordsCache;
  Map<int, SurahMetadata>? _surahsCache;

  /// Initialize the service by loading the database and JSON files
  Future<void> initialize() async {
    await _initializeDatabase();
    await _loadWords();
    await _loadSurahs();
  }

  /// Copy the database from assets to the app's documents directory
  Future<void> _initializeDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'layout.db');

    // Check if database exists
    final exists = await databaseExists(path);

    if (!exists) {
      // Copy from assets
      final data = await rootBundle.load('assets/layout.db');
      final bytes = data.buffer.asUint8List();
      await File(path).writeAsBytes(bytes, flush: true);
    }

    _database = await openDatabase(path, readOnly: true);
  }

  /// Load all words from the JSON file into memory
  Future<void> _loadWords() async {
    final String jsonString =
        await rootBundle.loadString('assets/word by word glyph.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);

    _wordsCache = {};
    jsonData.forEach((key, value) {
      final word = QuranWord.fromJson(value as Map<String, dynamic>);
      _wordsCache![key] = word;
    });
  }

  /// Load surah metadata from the JSON file
  Future<void> _loadSurahs() async {
    final String jsonString =
        await rootBundle.loadString('assets/quran-metadata-surah-name.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);

    _surahsCache = {};
    jsonData.forEach((key, value) {
      final surah = SurahMetadata.fromJson(value as Map<String, dynamic>);
      _surahsCache![surah.id] = surah;
    });
  }

  /// Get all lines for a specific page
  Future<List<MushafPageLine>> getPageLines(int pageNumber) async {
    if (_database == null) {
      await initialize();
    }

    final List<Map<String, dynamic>> maps = await _database!.query(
      'pages',
      where: 'page_number = ?',
      whereArgs: [pageNumber],
      orderBy: 'line_number ASC',
    );

    return maps.map((map) => MushafPageLine.fromMap(map)).toList();
  }

  /// Get a word by its ID
  QuranWord? getWordById(int wordId) {
    // Find the word by ID in the cache
    try {
      return _wordsCache?.values.firstWhere(
        (word) => word.id == wordId,
      );
    } catch (e) {
      print('Warning: Word with ID $wordId not found');
      return null;
    }
  }

  /// Get words for a line (between first_word_id and last_word_id)
  List<QuranWord> getWordsForLine(int firstWordId, int lastWordId) {
    final words = <QuranWord>[];
    for (int i = firstWordId; i <= lastWordId; i++) {
      final word = getWordById(i);
      if (word != null) {
        words.add(word);
      }
    }
    return words;
  }

  /// Get surah metadata by ID
  SurahMetadata? getSurahById(int surahId) {
    return _surahsCache?[surahId];
  }

  /// Get the font family name for a specific page
  String getFontFamilyForPage(int pageNumber) {
    // Pad page number to 3 digits (e.g., 1 -> 001)
    final paddedPage = pageNumber.toString().padLeft(3, '0');
    return 'QCF_P$paddedPage';
  }

  /// Dispose the database connection
  Future<void> dispose() async {
    await _database?.close();
  }
}
