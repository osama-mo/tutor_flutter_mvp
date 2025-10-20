# Bug Fix: Type Cast Error - String to Int

## Problem
**Error**: `type 'String' is not a subtype of type int? in type cast`

## Root Cause
The SQLite database stores nullable integer fields (`first_word_id`, `last_word_id`, `surah_number`) in an inconsistent way:
- Sometimes as `NULL` (for surah_name and basmallah lines)
- Sometimes as actual integers (for ayah lines)
- SQLite's dynamic typing can cause these to be returned as strings in some cases

When querying the database, the type cast `map['first_word_id'] as int?` was failing because the value could be:
1. `null` ✅ (works fine)
2. An actual `int` ✅ (works fine)
3. A `String` representation of a number ❌ (caused the error)
4. An empty string ❌ (caused the error)

## Solution
Added a safe type parsing helper method `_parseNullableInt()` in the `MushafPageLine` model that:

1. **Handles null values**: Returns `null` if value is `null`
2. **Handles integers**: Returns the value directly if already an `int`
3. **Handles string numbers**: Parses strings to integers using `int.tryParse()`
4. **Handles empty strings**: Treats empty strings as `null`
5. **Handles invalid values**: Returns `null` for any unparseable value

## Code Changes

### File: `lib/core/models/mushaf_page_line.dart`

**Before:**
```dart
factory MushafPageLine.fromMap(Map<String, dynamic> map) {
  return MushafPageLine(
    pageNumber: map['page_number'] as int,
    lineNumber: map['line_number'] as int,
    lineType: map['line_type'] as String,
    isCentered: (map['is_centered'] as int) == 1,
    firstWordId: map['first_word_id'] as int?,  // ❌ Could fail
    lastWordId: map['last_word_id'] as int?,    // ❌ Could fail
    surahNumber: map['surah_number'] as int?,   // ❌ Could fail
  );
}
```

**After:**
```dart
factory MushafPageLine.fromMap(Map<String, dynamic> map) {
  return MushafPageLine(
    pageNumber: map['page_number'] as int,
    lineNumber: map['line_number'] as int,
    lineType: map['line_type'] as String,
    isCentered: (map['is_centered'] as int) == 1,
    firstWordId: _parseNullableInt(map['first_word_id']),   // ✅ Safe
    lastWordId: _parseNullableInt(map['last_word_id']),     // ✅ Safe
    surahNumber: _parseNullableInt(map['surah_number']),    // ✅ Safe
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
```

### File: `lib/core/services/mushaf_service.dart`

Also improved error handling in `getWordById()`:

**Before:**
```dart
QuranWord? getWordById(int wordId) {
  return _wordsCache?.values.firstWhere(
    (word) => word.id == wordId,
    orElse: () => throw Exception('Word with ID $wordId not found'),  // ❌ Crashes app
  );
}
```

**After:**
```dart
QuranWord? getWordById(int wordId) {
  try {
    return _wordsCache?.values.firstWhere(
      (word) => word.id == wordId,
    );
  } catch (e) {
    print('Warning: Word with ID $wordId not found');  // ✅ Logs warning
    return null;  // ✅ Returns null instead of crashing
  }
}
```

## Testing
Created comprehensive unit tests in `test/models/mushaf_page_line_test.dart` that verify:
- ✅ Integer values are handled correctly
- ✅ Null values are handled correctly
- ✅ String numbers (e.g., "123") are parsed correctly
- ✅ Empty strings are treated as null

**All 4 tests pass** ✅

## Database Schema Reference
From analyzing `assets/layout.db`:

```sql
CREATE TABLE pages (
  page_number INTEGER,    -- Always an integer
  line_number INTEGER,    -- Always an integer
  line_type TEXT,         -- 'ayah', 'surah_name', 'basmallah'
  is_centered INTEGER,    -- 0 or 1 (boolean)
  first_word_id INTEGER,  -- Can be NULL or stored as TEXT in some cases
  last_word_id INTEGER,   -- Can be NULL or stored as TEXT in some cases
  surah_number INTEGER    -- Can be NULL or stored as TEXT in some cases
);
```

## Example Data
```
page | line | type        | first_word_id | last_word_id | surah
-----|------|-------------|---------------|--------------|-------
1    | 1    | surah_name  | NULL          | NULL         | 1
1    | 2    | ayah        | 1             | 5            | NULL
1    | 3    | ayah        | 6             | 10           | NULL
```

## Status
✅ **Fixed and Tested**

The app should now run without the type cast error. The code gracefully handles all possible data type variations from the SQLite database.

## How to Verify
Run the app:
```bash
flutter run
```

Expected behavior:
1. App launches successfully
2. Page 1 displays with all lines (surah name, ayah lines)
3. Can navigate between pages without errors
4. All text renders correctly with proper fonts

---
**Fix Date**: October 20, 2025
**Status**: ✅ Resolved
