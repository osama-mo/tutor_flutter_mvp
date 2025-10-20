import 'package:flutter/material.dart';
import '../../core/models/mushaf_page_line.dart';
import '../../core/services/mushaf_service.dart';

/// Widget that renders a single Mushaf page
class MushafPageRenderer extends StatelessWidget {
  final int pageNumber;
  final MushafService mushafService;

  const MushafPageRenderer({
    super.key,
    required this.pageNumber,
    required this.mushafService,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<MushafPageLine>>(
      future: mushafService.getPageLines(pageNumber),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text('Error: ${snapshot.error}'),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('No data found for this page'),
          );
        }

        final lines = snapshot.data!;
        final fontFamily = mushafService.getFontFamilyForPage(pageNumber);

        return Container(
          color: const Color(0xFFF5F5DC), // Beige background like traditional Mushaf
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
            children: [
              // Page number header - minimal space
              Text(
                'Page $pageNumber',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.brown,
                ),
              ),
              const SizedBox(height: 4),
              // Render lines - no scrolling, fit to screen
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: lines.map((line) {
                    return _buildLine(line, fontFamily);
                  }).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Build a single line based on its type
  Widget _buildLine(MushafPageLine line, String fontFamily) {
    switch (line.lineType) {
      case 'surah_name':
        // Skip surah name, don't render it
        return const SizedBox.shrink();
      case 'basmallah':
        return _buildBasmallahLine(line, fontFamily);
      case 'ayah':
        return _buildAyahLine(line, fontFamily);
      default:
        return const SizedBox.shrink();
    }
  }

  /// Build a line showing Bismillah
  Widget _buildBasmallahLine(MushafPageLine line, String fontFamily) {
    // Common Bismillah text in Arabic
    const bismillahText = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

    return Text(
      bismillahText,
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        height: 1.5,
      ),
    );
  }

  /// Build a line showing Quran text (ayah)
  Widget _buildAyahLine(MushafPageLine line, String fontFamily) {
    if (line.firstWordId == null || line.lastWordId == null) {
      return const SizedBox.shrink();
    }

    final words = mushafService.getWordsForLine(
      line.firstWordId!,
      line.lastWordId!,
    );

    if (words.isEmpty) {
      return const SizedBox.shrink();
    }

    // Concatenate all word texts
    final lineText = words.map((word) => word.text).join(' ');

    return Text(
      lineText,
      textAlign: line.isCentered ? TextAlign.center : TextAlign.justify,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        height: 1.5,
      ),
    );
  }
}
