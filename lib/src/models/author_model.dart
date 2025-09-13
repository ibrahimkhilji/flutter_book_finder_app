// lib/models/author_model.dart
import 'package:equatable/equatable.dart';

class Author extends Equatable {
  final String key;
  final String name;
  final String? bio;
  final String? birthDate;
  final String? deathDate;
  final List<String>? alternateNames;

  const Author({
    required this.key,
    required this.name,
    this.bio,
    this.birthDate,
    this.deathDate,
    this.alternateNames,
  });

  factory Author.fromJson(Map<String, dynamic> json) {
    return Author(
      key: json['key'] ?? '',
      name: json['name'] ?? 'Unknown Author',
      bio: json['bio'] is String
          ? json['bio']
          : (json['bio'] is Map ? json['bio']['value'] : null),
      birthDate: json['birth_date'],
      deathDate: json['death_date'],
      alternateNames: List<String>.from(json['alternate_names'] ?? []),
    );
  }

  String get photoUrl {
    final olid = key.replaceAll('/authors/', '');
    return 'https://covers.openlibrary.org/a/olid/$olid-M.jpg';
  }

  @override
  List<Object?> get props => [
    key,
    name,
    bio,
    birthDate,
    deathDate,
    alternateNames,
  ];
}
