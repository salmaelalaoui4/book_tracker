import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import '../../widgets/book_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _performSearch(BookProvider bookProvider) {
    final query = _controller.text.trim();
    if (query.isEmpty) return;

    // Ferme le clavier pour éviter les erreurs d'affichage
    FocusManager.instance.primaryFocus?.unfocus();
    bookProvider.searchBooks(query);
  }

  @override
  Widget build(BuildContext context) {
    // On écoute les changements dans BookProvider
    final bookProvider = Provider.of<BookProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          'EXPLORER',
          style: TextStyle(
              fontWeight: FontWeight.w300,
              letterSpacing: 2,
              fontSize: 18
          ),
        ),
      ),
      body: Column(
        children: [
          // BARRE DE RECHERCHE
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFBFBFB),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: TextField(
                controller: _controller,
                style: const TextStyle(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Titre ou auteur...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.black),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _performSearch(bookProvider),
              ),
            ),
          ),

          const SizedBox(height: 10),

          // ZONE DES RÉSULTATS (Utilisation de Expanded obligatoire ici)
          Expanded(
            child: _buildContent(bookProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BookProvider bookProvider) {
    if (bookProvider.isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.black));
    }

    if (bookProvider.searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 60, color: Colors.grey.shade200),
            const SizedBox(height: 16),
            Text(
              'AUCUN RÉSULTAT',
              style: TextStyle(
                color: Colors.grey.shade300,
                letterSpacing: 2,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    // Liste des résultats
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: bookProvider.searchResults.length,
      itemBuilder: (context, index) {
        final book = bookProvider.searchResults[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: BookCard(book: book, isApiBook: true),
        );
      },
    );
  }
}