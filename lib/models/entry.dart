import 'package:dear_self/utils/id.dart';

enum Mood { awful, low, okay, good, great }

class Entry {
  final String id;
  final String journalId;
  final String title;
  final String body;
  final Mood mood;
  final DateTime createdAt;

  Entry({
    required this.journalId,
    required this.title,
    required this.body,
    required this.mood,
    required this.createdAt,
  }) : id = uuid.v6();

  const Entry._({
    required this.id,
    required this.journalId,
    required this.title,
    required this.body,
    required this.mood,
    required this.createdAt,
  });

  Entry copyWith({String? title, String? body, Mood? mood}) => Entry._(
    id: id,
    journalId: journalId,
    title: title ?? this.title,
    body: body ?? this.body,
    mood: mood ?? this.mood,
    createdAt: createdAt,
  );
}
