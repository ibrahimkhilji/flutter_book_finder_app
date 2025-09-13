// lib/models/book_model.dart
import 'package:equatable/equatable.dart';

class Book extends Equatable {
  final String key;
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final List<String> subjects;
  final String? description;

  const Book({
    required this.key,
    required this.title,
    required this.authors,
    this.firstPublishYear,
    this.coverId,
    this.subjects = const [],
    this.description,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      key: json['key'] ?? '',
      title: json['title'] ?? 'Unknown Title',
      authors: List<String>.from(json['author_name'] ?? []),
      firstPublishYear: json['first_publish_year'],
      coverId: json['cover_i'],
      subjects: List<String>.from(json['subject'] ?? []),
      description: json['description'] is String
          ? json['description']
          : (json['description'] is Map ? json['description']['value'] : null),
    );
  }

  String get coverUrl {
    if (coverId != null) {
      return 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
    }
    return '';
  }

  @override
  List<Object?> get props => [
    key,
    title,
    authors,
    firstPublishYear,
    coverId,
    subjects,
    description,
  ];
}
