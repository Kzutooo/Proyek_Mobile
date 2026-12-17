import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../models/reading_item.dart';
import '../state/library_state.dart';

/// Halaman detail buku yang menerima passing data berupa object model [Book].
class BookDetailPage extends StatelessWidget {
  final Book book;

  const BookDetailPage({super.key, required this.book});

  Future<void> _showReviewDialog(
    BuildContext context, {
    BookReview? existing,
  }) async {
    final result = await showDialog<({int rating, String comment})>(
      context: context,
      builder: (_) => _ReviewDialog(existing: existing),
    );

    if (result != null && context.mounted) {
      await context.read<LibraryState>().saveReview(
            id: existing?.id,
            book: book,
            rating: result.rating,
            comment: result.comment,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ulasan berhasil disimpan.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
      ),
      body: Consumer<LibraryState>(
        builder: (context, library, _) {
          final currentItem = library.findReadingItem(book.key);
          final reviews = library.reviewsForBook(book.key);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 110,
                      height: 160,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: book.coverUrl != null
                          ? Image.network(
                              book.coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.menu_book_rounded,
                                size: 48,
                              ),
                            )
                          : const Icon(Icons.menu_book_rounded, size: 48),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          book.author,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (book.publishYear != null)
                          Text('Tahun Terbit: ${book.publishYear}'),
                        if (book.subject != null) ...[
                          const SizedBox(height: 6),
                          Chip(
                            label: Text(
                              book.subject!,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Status Daftar Bacaan',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ReadingStatus.values.map((status) {
                  final isSelected = currentItem?.status == status;
                  return ChoiceChip(
                    key: Key('status_chip_${status.code}'),
                    label: Text(status.label),
                    selected: isSelected,
                    onSelected: (_) async {
                      await context
                          .read<LibraryState>()
                          .upsertReadingItem(book, status);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Buku ditandai sebagai "${status.label}".',
                            ),
                          ),
                        );
                      }
                    },
                  );
                }).toList(),
              ),
              if (currentItem != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () async {
                      await context
                          .read<LibraryState>()
                          .removeReadingItem(currentItem);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Buku dihapus dari daftar bacaan.'),
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus dari Daftar Bacaan'),
                  ),
                ),
              ],
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ulasan Pribadi (${reviews.length})',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  FilledButton.tonalIcon(
                    key: const Key('add_review_button'),
                    onPressed: () => _showReviewDialog(context),
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Tulis Ulasan'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (reviews.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Belum ada ulasan pribadi untuk buku ini. Tekan "Tulis Ulasan" untuk menambahkan catatan.',
                    textAlign: TextAlign.center,
                  ),
                )
              else
                ...reviews.map(
                  (review) => Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ...List.generate(
                                5,
                                (i) => Icon(
                                  i < review.rating
                                      ? Icons.star
                                      : Icons.star_border,
                                  size: 18,
                                  color: Colors.amber,
                                ),
                              ),
                              const Spacer(),
                              IconButton(
                                tooltip: 'Edit',
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () =>
                                    _showReviewDialog(context, existing: review),
                              ),
                              IconButton(
                                tooltip: 'Hapus',
                                icon:
                                    const Icon(Icons.delete_outline, size: 18),
                                onPressed: () => context
                                    .read<LibraryState>()
                                    .deleteReview(review.id),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(review.comment),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ReviewDialog extends StatefulWidget {
  final BookReview? existing;

  const _ReviewDialog({this.existing});

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  late final TextEditingController _commentController;
  late int _selectedRating;

  @override
  void initState() {
    super.initState();
    _commentController = TextEditingController(
      text: widget.existing?.comment ?? '',
    );
    _selectedRating = widget.existing?.rating ?? 5;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Tulis Ulasan' : 'Edit Ulasan'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Rating'),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                final star = index + 1;
                return IconButton(
                  onPressed: () => setState(() => _selectedRating = star),
                  icon: Icon(
                    star <= _selectedRating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            TextField(
              key: const Key('review_comment_field'),
              controller: _commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan ulasan pribadi',
                hintText: 'Tulis ringkasan atau kesan membaca buku ini...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          key: const Key('save_review_button'),
          onPressed: () {
            final text = _commentController.text.trim();
            if (text.isEmpty) return;
            Navigator.pop(context, (rating: _selectedRating, comment: text));
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
