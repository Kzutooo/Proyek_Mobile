import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_item.dart';
import '../state/auth_state.dart';
import '../state/library_state.dart';
import 'book_detail_page.dart';

class ReadingListPage extends StatelessWidget {
  const ReadingListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final library = context.watch<LibraryState>();
    final uid = context.select<AuthState, String?>((a) => a.user?.uid);
    final items = library.filteredReadingList;

    return Column(
      children: [
        if (uid != null && library.repository.cloudService.isAvailable)
          StreamBuilder<List<ReadingItem>>(
            stream: library.repository.cloudService.watchReadingList(uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                color: theme.colorScheme.primaryContainer.withValues(alpha: 0.4),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_done_outlined, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Firestore Realtime aktif (${snapshot.data!.length} buku di cloud)',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              FilterChip(
                label: Text('Semua (${library.readingList.length})'),
                selected: library.selectedFilter == null,
                onSelected: (_) => context.read<LibraryState>().setFilter(null),
              ),
              const SizedBox(width: 8),
              ...ReadingStatus.values.map((status) {
                final count = library.countByStatus(status);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    key: Key('filter_${status.code}'),
                    label: Text('${status.label} ($count)'),
                    selected: library.selectedFilter == status,
                    onSelected: (_) =>
                        context.read<LibraryState>().setFilter(status),
                  ),
                );
              }),
            ],
          ),
        ),
        Expanded(
          child: library.isLoadingLocal
              ? const Center(child: CircularProgressIndicator())
              : items.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.bookmarks_outlined,
                              size: 52,
                              color: theme.colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              library.selectedFilter == null
                                  ? 'Daftar bacaan masih kosong.\nCari buku di tab Katalog untuk menambahkannya.'
                                  : 'Belum ada buku dengan status "${library.selectedFilter!.label}".',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return Card(
                          child: ListTile(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      BookDetailPage(book: item.book),
                                ),
                              );
                            },
                            leading: CircleAvatar(
                              backgroundColor:
                                  theme.colorScheme.primaryContainer,
                              child: Icon(
                                _statusIcon(item.status),
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            title: Text(
                              item.book.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${item.book.author} • ${item.status.label}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Icon(
                                    item.isSynced
                                        ? Icons.cloud_done
                                        : Icons.cloud_off,
                                    size: 16,
                                    color: item.isSynced
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.outline,
                                  ),
                                ],
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              tooltip: 'Ubah status',
                              onSelected: (value) async {
                                if (value == 'delete') {
                                  await context
                                      .read<LibraryState>()
                                      .removeReadingItem(item);
                                } else {
                                  final newStatus =
                                      ReadingStatus.fromCode(value);
                                  await context
                                      .read<LibraryState>()
                                      .updateStatus(item.bookKey, newStatus);
                                }
                              },
                              itemBuilder: (_) => [
                                ...ReadingStatus.values.map(
                                  (status) => PopupMenuItem<String>(
                                    value: status.code,
                                    child: Text('Pindah ke ${status.label}'),
                                  ),
                                ),
                                const PopupMenuDivider(),
                                const PopupMenuItem<String>(
                                  value: 'delete',
                                  child: Text('Hapus'),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  IconData _statusIcon(ReadingStatus status) {
    switch (status) {
      case ReadingStatus.wantToRead:
        return Icons.bookmark_add_outlined;
      case ReadingStatus.reading:
        return Icons.auto_stories_outlined;
      case ReadingStatus.finished:
        return Icons.check_circle_outline;
    }
  }
}
