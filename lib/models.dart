/// Data models for Abubakar Diary.
///
/// An entry is one sher (a couplet or a short poem, any number of lines,
/// Urdu script or Roman). Entries live in exactly one category ("Bab")
/// or in no category at all ([DiaryEntry.categoryId] == null).
library;

class DiaryCategory {
  final String id;
  final String name;

  const DiaryCategory({required this.id, required this.name});

  factory DiaryCategory.fromJson(Map<String, dynamic> json) {
    return DiaryCategory(
      id: json['id'] as String,
      name: json['name'] as String,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
      };
}

class DiaryEntry {
  final String id;

  /// The sher itself. May contain newlines.
  final String text;

  /// Poet name; empty string when not given.
  final String poet;

  /// Owning category id, or null for "no category".
  final String? categoryId;

  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  const DiaryEntry({
    required this.id,
    required this.text,
    required this.poet,
    required this.categoryId,
    required this.favorite,
    required this.createdAt,
    required this.updatedAt,
  });

  DiaryEntry copyWith({
    String? text,
    String? poet,
    String? categoryId,
    bool clearCategory = false,
    bool? favorite,
    DateTime? updatedAt,
  }) {
    return DiaryEntry(
      id: id,
      text: text ?? this.text,
      poet: poet ?? this.poet,
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      favorite: favorite ?? this.favorite,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String,
      text: json['text'] as String,
      poet: (json['poet'] as String?) ?? '',
      categoryId: json['categoryId'] as String?,
      favorite: (json['favorite'] as bool?) ?? false,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'text': text,
        'poet': poet,
        'categoryId': categoryId,
        'favorite': favorite,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}
