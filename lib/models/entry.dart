import 'mood.dart';

class Entry {
  final String id;
  final String journalId;
  final String title;
  final String body;
  final Mood? mood;
  final String sceneId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> photos;

  Entry({
    required this.id,
    required this.journalId,
    required this.title,
    required this.body,
    this.mood,
    required this.sceneId,
    required this.createdAt,
    required this.updatedAt,
    this.photos = const [],
  });

  String get displayTitle {
    if (title.trim().isNotEmpty) {
      return title.trim();
    }

    final lines = body.split('\n');
    for (final line in lines) {
      if (line.trim().isNotEmpty) {
        return line.trim();
      }
    }

    return '';
  }

  Entry copyWith({
    String? id,
    String? journalId,
    String? title,
    String? body,
    Mood? mood,
    bool clearMood = false,
    String? sceneId,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? photos,
  }) {
    Mood? newMood = mood ?? this.mood;
    if (clearMood) {
      newMood = null;
    }

    return Entry(
      id: id ?? this.id,
      journalId: journalId ?? this.journalId,
      title: title ?? this.title,
      body: body ?? this.body,
      mood: newMood,
      sceneId: sceneId ?? this.sceneId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      photos: photos ?? this.photos,
    );
  }
}
