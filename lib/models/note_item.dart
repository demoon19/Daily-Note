import 'package:isar/isar.dart';

part 'note_item.g.dart';

@collection
class NoteItem {
  Id id = Isar.autoIncrement;
  late String title;
  late String content;
  late List<String> tags;
  late DateTime createdAt;
  late DateTime updatedAt;
  late String origin;

  NoteItem({
    this.id = Isar.autoIncrement,
    required this.title,
    required this.content,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    required this.origin,
  });

  factory NoteItem.fromJson(Map<String, dynamic> json) {
    return NoteItem(
      id: json['id'] ?? Isar.autoIncrement,
      title: json['title'],
      content: json['content'],
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      origin: json['origin'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'tags': tags,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'origin': origin,
    };
  }
}