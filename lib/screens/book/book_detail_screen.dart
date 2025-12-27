import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/book.dart';
import '../../providers/book_provider.dart';
import '../../providers/auth_provider.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;
  final bool isFromSearch; // Permet de savoir si on vient de la recherche ou de la home

  const BookDetailScreen({
    super.key,
    required this.book,
    this.isFromSearch = false,
  });

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  late double _currentPage;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.book.currentPage.toDouble();
  }

  void _showDeleteDialog(BuildContext context, BookProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Supprimer le livre ?"),
        content: const Text("Cette action est irréversible."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              await provider.removeBook(widget.book);
              if (mounted) {
                Navigator.pop(context); // Ferme le dialog
                Navigator.pop(context); // Retour à la home
              }
            },
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        actions: [
          // On affiche le bouton supprimer SEULEMENT si le livre fait déjà partie de la collection
          if (!widget.isFromSearch)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.black45),
              onPressed: () => _showDeleteDialog(context, bookProvider),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// COVER DU LIVRE
            Center(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: widget.book.thumbnail.isNotEmpty
                      ? Image.network(widget.book.thumbnail, height: 260, fit: BoxFit.cover)
                      : Container(
                    height: 260, width: 180,
                    color: Colors.grey.shade100,
                    child: const Icon(Icons.book, size: 60, color: Colors.grey),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),

            /// TITRE & AUTEUR
            Center(
              child: Column(
                children: [
                  Text(
                    widget.book.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.book.author.toUpperCase(),
                    style: const TextStyle(fontSize: 14, color: Colors.blueAccent, fontWeight: FontWeight.w600, letterSpacing: 1.2),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            /// --- LOGIQUE CONDITIONNELLE : RECHERCHE VS COLLECTION ---

            if (!widget.isFromSearch) ...[
              /// SECTION PROGRESSION (Uniquement collection)
              const Text("VOTRE LECTURE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFBFBFB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade100),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${_currentPage.toInt()} / ${widget.book.pageCount} pages', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('${((_currentPage / (widget.book.pageCount > 0 ? widget.book.pageCount : 1)) * 100).toInt()}%', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Slider(
                      value: _currentPage,
                      min: 0,
                      max: widget.book.pageCount > 0 ? widget.book.pageCount.toDouble() : 1,
                      activeColor: Colors.black,
                      inactiveColor: Colors.black.withOpacity(0.05),
                      onChanged: (value) => setState(() => _currentPage = value),
                      onChangeEnd: (value) {
                        widget.book.currentPage = value.toInt();
                        if (widget.book.currentPage == widget.book.pageCount && widget.book.pageCount > 0) {
                          widget.book.status = 'completed';
                        } else if (widget.book.currentPage > 0) {
                          widget.book.status = 'reading';
                        }
                        bookProvider.updateBook(widget.book);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              /// STATUT (Uniquement collection)
              const Text("STATUT", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: widget.book.status,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFFBFBFB),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                ),
                items: const [
                  DropdownMenuItem(value: 'toRead', child: Text('À lire')),
                  DropdownMenuItem(value: 'reading', child: Text('En cours')),
                  DropdownMenuItem(value: 'completed', child: Text('Terminé')),
                ],
                onChanged: (value) {
                  setState(() => widget.book.status = value!);
                  bookProvider.updateBook(widget.book);
                },
              ),
            ] else ...[
              /// BOUTON D'AJOUT (Uniquement recherche)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final userId = authProvider.currentUser?.id;
                    if (userId != null) {
                      bookProvider.addBookForUser(widget.book, userId);
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Livre ajouté à votre collection !')),
                      );
                    }
                  },
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: const Text("AJOUTER À MA LISTE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            /// RÉSUMÉ (Affiché dans les deux cas)
            const Text("RÉSUMÉ", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
            const SizedBox(height: 12),
            Text(
              widget.book.description.isNotEmpty ? widget.book.description : 'Aucune description disponible pour ce livre.',
              style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}