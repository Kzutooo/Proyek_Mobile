import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_state.dart';
import 'recommend_book_page.dart';

class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<LibraryState>(
      builder: (context, library, _) {
        final reviews = library.reviews;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Card(
                color: theme.colorScheme.secondaryContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.volunteer_activism_outlined,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  title: const Text('Usulkan Buku Referensi'),
                  subtitle: const Text(
                    'Kirim rekomendasi buku mata kuliah via REST API (POST).',
                  ),
                  trailing: FilledButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const RecommendBookPage(),
                        ),
                      );
                    },
                    child: const Text('Usulkan'),
                  ),
                ),
              ),
            ),
            Expanded(
              child: reviews.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.rate_review_outlined,
                              size: 52,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Belum ada catatan ulasan pribadi.\nBuka halaman detail buku untuk menambahkan ulasan.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: reviews.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final review = reviews[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        review.bookTitle,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Hapus ulasan',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => context
                                          .read<LibraryState>()
                                          .deleteReview(review.id),
                                    ),
                                  ],
                                ),
                                Row(
                                  children: [
                                    ...List.generate(
                                      5,
                                      (i) => Icon(
                                        i < review.rating
                                            ? Icons.star
                                            : Icons.star_border,
                                        size: 16,
                                        color: Colors.amber,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      review.isSynced
                                          ? Icons.cloud_done
                                          : Icons.cloud_off,
                                      size: 14,
                                      color: review.isSynced
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.outline,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(review.comment),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
