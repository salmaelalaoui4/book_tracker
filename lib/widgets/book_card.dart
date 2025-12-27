import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/book.dart';
import '../providers/book_provider.dart';
import '../providers/auth_provider.dart';
// NE PAS OUBLIER CET IMPORT
import '../screens/book/book_detail_screen.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final bool isApiBook;

  const BookCard({super.key, required this.book, this.isApiBook = false});

  @override
  Widget build(BuildContext context) {
    // listen: false est correct ici car on ne veut pas reconstruire
    // toute la carte si le provider change
    final bookProvider = Provider.of<BookProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.id;

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12), // Pour que l'effet de clic respecte les coins arrondis
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BookDetailScreen(
                book: book,
                isFromSearch: isApiBook,
              ),
            ),
          );
        },
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: book.thumbnail.isNotEmpty
                ? Image.network(
              book.thumbnail,
              width: 50,
              height: 75,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.book, size: 50),
            )
                : const Icon(Icons.book, size: 50),
          ),
          title: Text(
            book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: isApiBook
              ? IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.blueAccent),
            onPressed: () {
              if (userId != null) {
                bookProvider.addBookForUser(book, userId);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${book.title} ajouté !'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
          )
              : const Icon(Icons.chevron_right, color: Colors.grey),
        ),
      ),
    );
  }
}