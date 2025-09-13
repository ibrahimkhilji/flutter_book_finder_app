// lib/services/open_library_api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book_model.dart';
import '../models/author_model.dart';
import '../models/edittion_model.dart';

class OpenLibraryApi {
  static const String _baseUrl = 'https://openlibrary.org';
  static const Map<String, String> _headers = {
    'Accept': 'application/json',
    'User-Agent': 'BookFinder/1.0.0 (your-email@example.com)',
  };

  final http.Client client;

  OpenLibraryApi({http.Client? client}) : client = client ?? http.Client();

  Future<List<Book>> searchBooks({
    required String query,
    int page = 1,
    int limit = 20,
    String searchField = 'q',
  }) async {
    try {
      final params = {
        searchField: query,
        'page': page.toString(),
        'limit': limit.toString(),
        'fields': 'key,title,author_name,first_publish_year,cover_i,subject,description',
      };

      final uri = Uri.parse('$_baseUrl/search.json').replace(queryParameters: params);
      final response = await client.get(uri, headers: _headers).timeout(
        const Duration(seconds: 10),
        onTimeout: () => http.Response('Timeout', 408),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> docs = data['docs'] ?? [];
        return docs.map((json) => Book.fromJson(json)).toList();
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded. Please try again later.');
      } else {
        throw Exception('Failed to search books: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Search failed: $e');
    }
  }

  Future<Book> getWork(String workId) async {
    try {
      final uri = Uri.parse('$_baseUrl$workId.json');
      final response = await client.get(uri, headers: _headers).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Book.fromJson(data);
      } else {
        throw Exception('Failed to fetch work: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load work details: $e');
    }
  }

  Future<List<Edition>> getEditions(String workId, {int limit = 20, int offset = 0}) async {
    try {
      final params = {
        'limit': limit.toString(),
        'offset': offset.toString(),
      };

      final uri = Uri.parse('$_baseUrl$workId/editions.json').replace(queryParameters: params);
      final response = await client.get(uri, headers: _headers).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> entries = data['entries'] ?? [];
        return entries.map((json) => Edition.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch editions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load editions: $e');
    }
  }

  Future<Author> getAuthor(String authorId) async {
    try {
      final uri = Uri.parse('$_baseUrl$authorId.json');
      final response = await client.get(uri, headers: _headers).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Author.fromJson(data);
      } else {
        throw Exception('Failed to fetch author: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load author details: $e');
    }
  }

  Future<List<Book>> getAuthorWorks(String authorId, {int limit = 20, int offset = 0}) async {
    try {
      final params = {
        'limit': limit.toString(),
        'offset': offset.toString(),
      };

      final uri = Uri.parse('$_baseUrl$authorId/works.json').replace(queryParameters: params);
      final response = await client.get(uri, headers: _headers).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> entries = data['entries'] ?? [];
        return entries.map((json) => Book.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch author works: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load author works: $e');
    }
  }

  Future<List<Book>> getSubjectBooks(String subject, {int limit = 20, int offset = 0}) async {
    try {
      final params = {
        'limit': limit.toString(),
        'offset': offset.toString(),
        'details': 'true',
      };

      final uri = Uri.parse('$_baseUrl/subjects/$subject.json').replace(queryParameters: params);
      final response = await client.get(uri, headers: _headers).timeout(
        const Duration(seconds: 10),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> works = data['works'] ?? [];
        return works.map((json) => Book.fromJson(json)).toList();
      } else {
        throw Exception('Failed to fetch subject books: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to load subject books: $e');
    }
  }

  void dispose() {
    client.close();
  }
}