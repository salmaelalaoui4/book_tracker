import 'package:flutter/material.dart';
import '../models/book.dart';
import '../data/local/database_helper.dart';
import '../data/remote/book_api_service.dart'; // Correct import

class BookProvider extends ChangeNotifier {
  final List<Book> _books = [];
  final List<Book> _searchResults = [];
  bool _isLoading = false;

  final DatabaseHelper _db = DatabaseHelper.instance; //  Add DB instance
  final BookApiService _api = BookApiService(); //  API instance

  List<Book> get books => _books;
  List<Book> get searchResults => _searchResults;
  bool get isLoading => _isLoading;

  // ================== BOOKS ==================
  Future<void> loadBooksForUser(int userId) async {
    _books.clear();
    _books.addAll(await _db.getBooksForUser(userId));
    notifyListeners();
  }

  Future<void> addBookForUser(Book book, int userId) async {
    final bookToInsert = Book(
      id: book.id, // keep API ID
      title: book.title,
      author: book.author,
      thumbnail: book.thumbnail,
      pageCount: book.pageCount,
      currentPage: book.currentPage,
      status: book.status,
      description: book.description,
      userId: userId, // add current user ID for local DB
    );

    await _db.insertBookForUser(bookToInsert, userId);
    _books.add(bookToInsert);
    notifyListeners();
  }



  Future<void> updateBook(Book book) async {
    await _db.updateBook(book);
    notifyListeners();
  }

  Future<void> removeBook(Book book) async {
    _books.remove(book);
    await _db.deleteBook(book.id);
    notifyListeners();
  }

  // ================== SEARCH ==================
  Future<void> searchBooks(String query) async {
    if (query.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      // 1️ Fetch books from API
      final apiResults = await _api.searchBooks(query);

      // 2⃣ Clear previous results and add new
      _searchResults
        ..clear()
        ..addAll(apiResults);
    } catch (e) {
      debugPrint('Error searching books: $e');
      _searchResults.clear();
    }

    _isLoading = false;
    notifyListeners();
  }
}
