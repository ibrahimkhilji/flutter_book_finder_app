// lib/models/edition_model.dart
import 'package:equatable/equatable.dart';

class Edition extends Equatable {
  final String key;
  final String title;
  final List<String> authors;
  final int? publishYear;
  final List<String> publishers;
  final List<String> isbns;
  final int? numberOfPages;
  final int? coverId;
  final List<String> languages;

  const Edition({
    required this.key,
    required this.title,
    required this.authors,
    this.publishYear,
    this.publishers = const [],
    this.isbns = const [],
    this.numberOfPages,
    this.coverId,
    this.languages = const [],
  });

  factory Edition.fromJson(Map<String, dynamic> json) {
    return Edition(
      key: json['key'] ?? '',
      title: json['title'] ?? 'Unknown Title',
      authors: List<String>.from(json['author_names'] ?? []),
      publishYear: _parsePublishYear(json['publish_date']),
      publishers: List<String>.from(json['publisher'] ?? []),
      isbns: List<String>.from(json['isbn'] ?? []),
      numberOfPages: json['number_of_pages'],
      coverId: json['cover_i'],
      languages: List<String>.from(json['language'] ?? []),
    );
  }

  static int? _parsePublishYear(dynamic publishDate) {
    if (publishDate is String) {
      final yearRegex = RegExp(r'\d{4}');
      final match = yearRegex.firstMatch(publishDate);
      if (match != null) {
        return int.tryParse(match.group(0)!);
      }
    }
    return null;
  }

  String get coverUrl {
    if (coverId != null) {
      return 'https://covers.openlibrary.org/b/id/$coverId-S.jpg';
    }
    return '';
  }

  @override
  List<Object?> get props => [
    key,
    title,
    authors,
    publishYear,
    publishers,
    isbns,
    numberOfPages,
    coverId,
    languages,
  ];
}
