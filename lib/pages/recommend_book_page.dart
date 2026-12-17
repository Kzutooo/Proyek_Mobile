import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book_recommendation.dart';
import '../state/library_state.dart';

/// Halaman kirim rekomendasi buku referensi (operasi tulis REST API POST).
class RecommendBookPage extends StatefulWidget {
  const RecommendBookPage({super.key});

  @override
  State<RecommendBookPage> createState() => _RecommendBookPageState();
}

class _RecommendBookPageState extends State<RecommendBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _courseController = TextEditingController();
  final _reasonController = TextEditingController();

  bool _isSubmitting = false;
  BookRecommendation? _lastResult;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _courseController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    try {
      final recommendation = BookRecommendation(
        bookTitle: _titleController.text.trim(),
        author: _authorController.text.trim(),
        courseName: _courseController.text.trim(),
        reason: _reasonController.text.trim(),
      );
      final response = await context
          .read<LibraryState>()
          .submitRecommendation(recommendation);
      if (!mounted) return;
      setState(() => _lastResult = response);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Usulan buku terkirim ke server (ID #${response.id ?? '-'}).',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usulkan Buku Referensi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Rekomendasikan buku referensi mata kuliah untuk katalog perpustakaan kampus.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('rec_title_field'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Judul Buku',
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('rec_author_field'),
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: 'Penulis',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Penulis wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('rec_course_field'),
                controller: _courseController,
                decoration: const InputDecoration(
                  labelText: 'Mata Kuliah Terkait',
                  hintText: 'Contoh: Pemrograman Mobile',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Mata kuliah wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('rec_reason_field'),
                controller: _reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alasan Rekomendasi',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Alasan wajib diisi'
                    : null,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const Key('rec_submit_button'),
                onPressed: _isSubmitting ? null : _submit,
                icon: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
                label: Text(_isSubmitting ? 'Mengirim...' : 'Kirim Usulan'),
              ),
              if (_lastResult != null) ...[
                const SizedBox(height: 20),
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Terkirim (ID Respons: ${_lastResult!.id})',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text('Judul: ${_lastResult!.bookTitle}'),
                        Text('Mata Kuliah: ${_lastResult!.courseName}'),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
