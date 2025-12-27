import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/book.dart';

class BookApiService {
  static const String _baseUrl =
      'https://www.googleapis.com/books/v1/volumes';

  Future<List<Book>> searchBooks(String query) async {
    final url = Uri.parse('$_baseUrl?q=$query');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List items = data['items'] ?? [];

      return items.map((item) => Book.fromApi(item)).toList();
    } else {
      throw Exception('Erreur lors du chargement des livres');
    }
  }
}
