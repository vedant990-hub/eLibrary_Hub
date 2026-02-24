import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/library_service.dart';
import '../widgets/book_card.dart';
import '../widgets/search_bar_widget.dart';
import 'book_detail_screen.dart';

/// Catalog screen for discovering and searching books.
class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final _libraryService = LibraryService();
  String _searchQuery = '';
  String _selectedCategory = 'All';
  List<Book> _filteredBooks = [];

  @override
  void initState() {
    super.initState();
    _applyFilters();
  }

  void _applyFilters() {
    List<Book> books;
    if (_searchQuery.trim().isNotEmpty) {
      books = _libraryService.searchBooks(_searchQuery);
    } else {
      books = _libraryService.getBooksByCategory(_selectedCategory);
    }
    setState(() => _filteredBooks = books);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = _libraryService.getCategories();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Books'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SearchBarWidget(
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _applyFilters();
                });
              },
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: categories
                  .map((cat) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (_) {
                            setState(() {
                              _selectedCategory = cat;
                              _applyFilters();
                            });
                          },
                        ),
                      ))
                  .toList(),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _filteredBooks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 64,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No books found',
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          'Try a different search or category',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredBooks.length,
                    itemBuilder: (_, i) {
                      final book = _filteredBooks[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BookCard(
                          book: book,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => BookDetailScreen(book: book),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
