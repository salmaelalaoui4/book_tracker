import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/book_provider.dart';
import '../../models/book.dart';
import '../../routes/app_routes.dart';
import '../book/book_detail_screen.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.currentUser != null) {
        Provider.of<BookProvider>(context, listen: false).loadBooksForUser(auth.currentUser!.id!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB), // Blanc cassé
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Ma Collection',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w300, fontSize: 22, letterSpacing: 1.2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined, color: Colors.black54),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.profile),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blueAccent,
          indicatorWeight: 2,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.grey.shade400,
          labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          tabs: const [
            Tab(text: "À LIRE"),
            Tab(text: "EN COURS"),
            Tab(text: "LUS"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildBookList(bookProvider.books, 'toRead'),
          _buildBookList(bookProvider.books, 'reading'),
          _buildBookList(bookProvider.books, 'completed'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
        backgroundColor: Colors.black,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildBookList(List<Book> allBooks, String status) {
    final books = allBooks.where((b) => b.status == status).toList();
    if (books.isEmpty) return _buildEmptyState();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        double progress = book.pageCount == 0 ? 0 : book.currentPage / book.pageCount;

        return Padding(
          padding: const EdgeInsets.only(bottom: 18),
          child: InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookDetailScreen(book: book))),
            child: Container(
              height: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))
                ],
              ),
              child: Row(
                children: [
                  // Petite bordure colorée pour le statut
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: progress >= 1.0 ? Colors.green : Colors.blueAccent,
                      borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), bottomLeft: Radius.circular(12)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Cover miniature
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: book.thumbnail.isNotEmpty
                        ? Image.network(book.thumbnail, width: 60, height: 85, fit: BoxFit.cover)
                        : Container(width: 60, height: 85, color: Colors.grey.shade100, child: const Icon(Icons.book, size: 20)),
                  ),
                  const SizedBox(width: 16),
                  // Détails
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(book.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15), maxLines: 1),
                        Text(book.author, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                        const SizedBox(height: 12),
                        // Barre de progression très fine
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 2,
                                backgroundColor: Colors.grey.shade50,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text("${(progress * 100).toInt()}%", style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Menu
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz, color: Colors.black26),
                    onSelected: (val) {
                      book.status = val;
                      Provider.of<BookProvider>(context, listen: false).updateBook(book);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'toRead', child: Text('📘 À lire')),
                      const PopupMenuItem(value: 'reading', child: Text('📖 En cours')),
                      const PopupMenuItem(value: 'completed', child: Text('✅ Terminé')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Text("AUCUN LIVRE", style: TextStyle(letterSpacing: 2, color: Colors.grey.shade300, fontWeight: FontWeight.bold)),
    );
  }
}