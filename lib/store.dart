import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// All diary state, persisted locally with shared_preferences as JSON.
///
/// Keys (do not rename — user data lives under them):
///   diary_entries_v1     JSON list of DiaryEntry
///   diary_categories_v1  JSON list of DiaryCategory
///   diary_dark_mode      bool
///
/// The diary starts completely empty: no seed entries and no seed
/// categories. The owner creates his own categories ("Abwab").
class DiaryStore extends ChangeNotifier {
  static const String _entriesKey = 'diary_entries_v1';
  static const String _categoriesKey = 'diary_categories_v1';
  static const String _darkKey = 'diary_dark_mode';

  List<DiaryEntry> _entries = <DiaryEntry>[];
  List<DiaryCategory> _categories = <DiaryCategory>[];
  bool _darkMode = false;
  bool _loaded = false;

  List<DiaryEntry> get entries => List<DiaryEntry>.unmodifiable(_entries);
  List<DiaryCategory> get categories =>
      List<DiaryCategory>.unmodifiable(_categories);
  bool get darkMode => _darkMode;
  bool get loaded => _loaded;

  String newId() => DateTime.now().microsecondsSinceEpoch.toString();

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _darkMode = prefs.getBool(_darkKey) ?? false;
    _entries = _decodeEntries(prefs.getString(_entriesKey));
    _categories = _decodeCategories(prefs.getString(_categoriesKey));
    _sortEntries();
    _loaded = true;
    notifyListeners();
  }

  List<DiaryEntry> _decodeEntries(String? raw) {
    if (raw == null || raw.isEmpty) return <DiaryEntry>[];
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! List) return <DiaryEntry>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DiaryEntry.fromJson)
          .toList();
    } catch (_) {
      return <DiaryEntry>[];
    }
  }

  List<DiaryCategory> _decodeCategories(String? raw) {
    if (raw == null || raw.isEmpty) return <DiaryCategory>[];
    try {
      final dynamic decoded = jsonDecode(raw);
      if (decoded is! List) return <DiaryCategory>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(DiaryCategory.fromJson)
          .toList();
    } catch (_) {
      return <DiaryCategory>[];
    }
  }

  void _sortEntries() {
    _entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> _saveEntries() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _entriesKey,
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> _saveCategories() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _categoriesKey,
      jsonEncode(_categories.map((c) => c.toJson()).toList()),
    );
  }

  // --- entries ---------------------------------------------------------

  Future<void> addEntry({
    required String text,
    required String poet,
    required String? categoryId,
    required bool favorite,
  }) async {
    final DateTime now = DateTime.now();
    _entries.add(
      DiaryEntry(
        id: newId(),
        text: text,
        poet: poet,
        categoryId: categoryId,
        favorite: favorite,
        createdAt: now,
        updatedAt: now,
      ),
    );
    _sortEntries();
    notifyListeners();
    await _saveEntries();
  }

  Future<void> updateEntry(
    DiaryEntry entry, {
    required String text,
    required String poet,
    required String? categoryId,
    required bool favorite,
  }) async {
    final int i = _entries.indexWhere((e) => e.id == entry.id);
    if (i < 0) return;
    _entries[i] = entry.copyWith(
      text: text,
      poet: poet,
      categoryId: categoryId,
      clearCategory: categoryId == null,
      favorite: favorite,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _saveEntries();
  }

  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
    await _saveEntries();
  }

  Future<void> toggleFavorite(DiaryEntry entry) async {
    final int i = _entries.indexWhere((e) => e.id == entry.id);
    if (i < 0) return;
    _entries[i] = entry.copyWith(favorite: !entry.favorite);
    notifyListeners();
    await _saveEntries();
  }

  // --- categories ------------------------------------------------------

  Future<void> addCategory(String name) async {
    _categories.add(DiaryCategory(id: newId(), name: name));
    notifyListeners();
    await _saveCategories();
  }

  /// Deleting a category keeps its entries; they become uncategorised.
  Future<void> deleteCategory(String id) async {
    _categories.removeWhere((c) => c.id == id);
    bool touched = false;
    for (int i = 0; i < _entries.length; i++) {
      if (_entries[i].categoryId == id) {
        _entries[i] = _entries[i].copyWith(clearCategory: true);
        touched = true;
      }
    }
    notifyListeners();
    await _saveCategories();
    if (touched) await _saveEntries();
  }

  String? categoryName(String? id) {
    if (id == null) return null;
    for (final DiaryCategory c in _categories) {
      if (c.id == id) return c.name;
    }
    return null;
  }

  int entryCountForCategory(String id) =>
      _entries.where((e) => e.categoryId == id).length;

  // --- settings --------------------------------------------------------

  Future<void> setDarkMode(bool value) async {
    _darkMode = value;
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkKey, value);
  }

  // --- backup ----------------------------------------------------------

  /// The whole diary as one plain-text document, grouped by category.
  String buildBackupText() {
    final StringBuffer out = StringBuffer();
    out.writeln('Abubakar Diary — Backup');
    out.writeln('=======================');
    out.writeln('');

    void writeEntry(DiaryEntry e) {
      out.writeln(e.text.trim());
      if (e.poet.trim().isNotEmpty) {
        out.writeln('— ${e.poet.trim()}');
      }
      out.writeln('(Likha gaya: ${formatDate(e.createdAt)})');
      out.writeln('');
      out.writeln('-----------------------');
      out.writeln('');
    }

    for (final DiaryCategory c in _categories) {
      final List<DiaryEntry> inCat =
          _entries.where((e) => e.categoryId == c.id).toList();
      if (inCat.isEmpty) continue;
      out.writeln('Bab: ${c.name}');
      out.writeln('-----------------------');
      out.writeln('');
      inCat.forEach(writeEntry);
    }

    final List<DiaryEntry> noCat =
        _entries.where((e) => e.categoryId == null).toList();
    // Entries whose category was deleted also land here.
    final List<DiaryEntry> orphans = _entries
        .where((e) =>
            e.categoryId != null && categoryName(e.categoryId) == null)
        .toList();
    final List<DiaryEntry> rest = <DiaryEntry>[...noCat, ...orphans];
    if (rest.isNotEmpty) {
      out.writeln('Baghair Bab ke ashaar');
      out.writeln('-----------------------');
      out.writeln('');
      rest.forEach(writeEntry);
    }
    return out.toString();
  }
}

/// "3 December 2026" — hand-rolled so the app needs no intl package.
String formatDate(DateTime d) {
  const List<String> months = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
