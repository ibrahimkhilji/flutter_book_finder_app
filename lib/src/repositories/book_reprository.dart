// lib/repositories/book_repository.dart
import 'package:flutter/foundation.dart';
import 'package:flutter_book_finder_app/src/services/open_library_api_service.dart';
import '../models/book_model.dart';
import '../models/author_model.dart';
import '../models/edittion_model.dart';

class BookRepository with ChangeNotifier {
  final OpenLibraryApi apiService;
  final Map<String, Book> _bookCache = {};
  final Map<String, Author> _authorCache = {};
  final Map<String, List<Edition>> _editionsCache = {};

  BookRepository({OpenLibraryApi? apiService})
    : apiService = apiService ?? OpenLibraryApi();

  Future<List<Book>> searchBooks({
    required String query,
    int page = 1,
    int limit = 20,
    String searchField = 'q',
  }) async {
    try {
      final books = await apiService.searchBooks(
        query: query,
        page: page,
        limit: limit,
        searchField: searchField,
      );

      // Cache the books
      for (final book in books) {
        _bookCache[book.key] = book;
      }

      notifyListeners();
      return books;
    } catch (e) {
      throw Exception('Search failed: $e');
    }
  }

  Future<Book> getWork(String workId) async {
    if (_bookCache.containsKey(workId)) {
      return _bookCache[workId]!;
    }

    try {
      final book = await apiService.getWork(workId);
      _bookCache[workId] = book;
      notifyListeners();
      return book;
    } catch (e) {
      throw Exception('Failed to load work: $e');
    }
  }

  Future<List<Edition>> getEditions(
    String workId, {
    int limit = 20,
    int offset = 0,
  }) async {
    final cacheKey = '$workId-$limit-$offset';
    if (_editionsCache.containsKey(cacheKey)) {
      return _editionsCache[cacheKey]!;
    }

    try {
      final editions = await apiService.getEditions(
        workId,
        limit: limit,
        offset: offset,
      );
      _editionsCache[cacheKey] = editions;
      notifyListeners();
      return editions;
    } catch (e) {
      throw Exception('Failed to load editions: $e');
    }
  }

  Future<Author> getAuthor(String authorId) async {
    if (_authorCache.containsKey(authorId)) {
      return _authorCache[authorId]!;
    }

    try {
      final author = await apiService.getAuthor(authorId);
      _authorCache[authorId] = author;
      notifyListeners();
      return author;
    } catch (e) {
      throw Exception('Failed to load author: $e');
    }
  }

  Future<List<Book>> getAuthorWorks(
    String authorId, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final works = await apiService.getAuthorWorks(
        authorId,
        limit: limit,
        offset: offset,
      );

      // Cache the books
      for (final book in works) {
        _bookCache[book.key] = book;
      }

      notifyListeners();
      return works;
    } catch (e) {
      throw Exception('Failed to load author works: $e');
    }
  }

  Future<List<Book>> getSubjectBooks(
    String subject, {
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final books = await apiService.getSubjectBooks(
        subject,
        limit: limit,
        offset: offset,
      );

      // Cache the books
      for (final book in books) {
        _bookCache[book.key] = book;
      }

      notifyListeners();
      return books;
    } catch (e) {
      throw Exception('Failed to load subject books: $e');
    }
  }

  void clearCache() {
    _bookCache.clear();
    _authorCache.clear();
    _editionsCache.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    apiService.dispose();
    super.dispose();
  }
}
