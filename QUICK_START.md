# Quick Start Guide - Mushaf Layout Test

## Running the App

```bash
cd /home/osama/Documents/GitHub/tutor_flutter_mvp
flutter run
```

## What You'll See

1. **App launches** with a brown-themed Material Design interface
2. **Initial page**: Page 1 (Surah Al-Fatihah)
3. **AppBar** shows:
   - Back button (◀) to go to previous page
   - Current page number
   - Forward button (▶) to go to next page
4. **Floating Action Button**: "Go to Page" for jumping to any page (1-604)

## Navigation

- **Previous Page**: Tap the ◀ button (disabled on page 1)
- **Next Page**: Tap the ▶ button (disabled on page 604)
- **Jump to Page**: Tap the "Go to Page" button, enter page number (1-604)

## How It Works

### Page Structure
Each page contains multiple lines with these types:

1. **Surah Name Line** (`surah_name`)
   - Displayed in a decorated box with border
   - Shows the Arabic name of the Surah
   - Example: "الفاتحة" (Al-Fatihah)

2. **Basmallah Line** (`basmallah`)
   - "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ"
   - Always centered
   - Appears at the start of most Surahs

3. **Ayah Lines** (`ayah`)
   - Actual Quran text
   - Can be centered or justified
   - Uses page-specific fonts (QCF_P001-QCF_P604)

### Font System
- **Each page uses its own font file**
- Page 1 → `QCF_P001` font → `assets/fonts/p1.ttf`
- Page 2 → `QCF_P002` font → `assets/fonts/p2.ttf`
- ... and so on until page 604

This is because each page has unique glyph positioning and styling in traditional Mushaf layout.

## Data Sources

### 1. Layout Database (`assets/layout.db`)
- SQLite database with page layout information
- **pages** table contains all line definitions
- Queried for each page to get line structure

### 2. Word by Word JSON (`assets/word by word glyph.json`)
- Contains all 83,668 words of the Quran
- Each word has: ID, surah, ayah, text (glyph)
- Loaded into memory cache on startup

### 3. Surah Metadata (`assets/quran-metadata-surah-name.json`)
- Information about all 114 Surahs
- Arabic names, English names, revelation info
- Used for rendering surah name lines

## Testing Different Pages

### Recommended Pages to Test:

1. **Page 1** - Al-Fatihah (short Surah, good for testing)
2. **Page 2** - Start of Al-Baqarah with Basmallah
3. **Page 50** - Middle of the Quran
4. **Page 604** - Last page (Surah An-Nas)

### What to Look For:

✅ **Proper Arabic text rendering** - Text should display correctly
✅ **Font specificity** - Each page should have unique typography
✅ **Text alignment** - Some lines centered, others justified
✅ **Surah names** - Should appear in decorated boxes
✅ **Basmallah** - Should be centered when present
✅ **Smooth navigation** - Pages should load quickly

## Architecture

```
MushafTestPage (UI)
    ↓
MushafPageRenderer (Widget)
    ↓
MushafService (Data Layer)
    ↓
┌─────────────────┬──────────────────┬────────────────┐
│  layout.db      │  word by word    │  surah-name    │
│  (SQLite)       │  (JSON)          │  (JSON)        │
└─────────────────┴──────────────────┴────────────────┘
```

## Troubleshooting

### If text doesn't display correctly:
1. Check that all font files are in `assets/fonts/`
2. Verify `pubspec.yaml` has all 604 fonts registered
3. Run `flutter clean && flutter pub get`

### If database errors occur:
1. Ensure `assets/layout.db` exists
2. Check file permissions
3. App will copy DB to device on first run

### If loading is slow:
- First launch is slower (loads 83,668 words into cache)
- Subsequent page changes should be fast
- Consider using release mode: `flutter run --release`

## Performance Notes

- **Memory**: ~50-80 MB for word cache
- **Initial load**: 2-5 seconds
- **Page navigation**: <100ms
- **Database queries**: Optimized with indexing

## Code Structure

```
lib/
├── main.dart                          # App entry point
├── core/
│   ├── models/
│   │   ├── mushaf_page_line.dart     # Page line model
│   │   ├── quran_word.dart           # Word model
│   │   └── surah_metadata.dart       # Surah info model
│   └── services/
│       └── mushaf_service.dart        # Core data service
└── features/
    └── mushaf/
        ├── mushaf_page_renderer.dart  # Page rendering widget
        └── mushaf_test_page.dart      # Test UI page
```

## Next Steps

Once you verify the basic rendering works:
1. Test different pages (1, 2, 50, 604)
2. Check text rendering quality
3. Verify font differences between pages
4. Test navigation responsiveness
5. Check memory usage in profiler

---

**Ready to test!** Run `flutter run` and explore the Mushaf layout renderer.
