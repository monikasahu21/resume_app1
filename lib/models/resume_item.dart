import 'dart:convert';
import 'package:uuid/uuid.dart';

final _uuid = Uuid();

class ResumeItem {
  String id;
  String title;
  String subtitle;
  String description;

  ResumeItem({
    String? id,
    required this.title,
    this.subtitle = '',
    this.description = '',
  }) : id = id ?? _uuid.v4();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'description': description,
    };
  }

  factory ResumeItem.fromMap(Map<String, dynamic> map) {
    return ResumeItem(
      id: map['id'] as String?,
      title: map['title'] ?? '',
      subtitle: map['subtitle'] ?? '',
      description: map['description'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory ResumeItem.fromJson(String source) => ResumeItem.fromMap(json.decode(source));
}
