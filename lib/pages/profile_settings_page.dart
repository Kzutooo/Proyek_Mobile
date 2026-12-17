import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/reading_item.dart';
import '../services/fcm_service.dart';
import '../state/auth_state.dart';
import '../state/library_state.dart';
import '../state/preferences_storage_state.dart';

class ProfileSettingsPage extends StatelessWidget {
  const ProfileSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthState>();
    final pref = context.watch<PreferencesState>();
    final fcm = context.read<FcmService>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  child: Text(
                    (auth.user?.displayName.isNotEmpty ?? false)
                        ? auth.user!.displayName[0].toUpperCase()
                        : 'M',
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.user?.displayName ?? 'Mahasiswa',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        auth.user?.email ?? '-',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        auth.isFirebaseMode
                            ? 'Firebase Auth Aktif'
                            : 'Mode Demo Lokal',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Consumer<LibraryState>(
          builder: (context, library, _) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Bacaan',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _StatTile(
                          label: 'Ingin Dibaca',
                          value:
                              '${library.countByStatus(ReadingStatus.wantToRead)}',
                        ),
                        _StatTile(
                          label: 'Dibaca',
                          value:
                              '${library.countByStatus(ReadingStatus.reading)}',
                        ),
                        _StatTile(
                          label: 'Selesai',
                          value:
                              '${library.countByStatus(ReadingStatus.finished)}',
                        ),
                        _StatTile(
                          label: 'Ulasan',
                          value: '${library.reviews.length}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              SwitchListTile(
                key: const Key('pref_dark_mode_switch'),
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Mode Gelap'),
                subtitle: const Text('Disimpan pada shared_preferences'),
                value: pref.isDarkMode,
                onChanged: (v) =>
                    context.read<PreferencesState>().toggleDarkMode(v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const Key('pref_grid_view_switch'),
                secondary: const Icon(Icons.grid_view_outlined),
                title: const Text('Tampilan Grid Katalog'),
                subtitle: const Text('Disimpan pada shared_preferences'),
                value: pref.isGridView,
                onChanged: (v) =>
                    context.read<PreferencesState>().toggleGridView(v),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Hapus Riwayat Pencarian'),
                subtitle:
                    Text('${pref.searchHistory.length} kata kunci tersimpan'),
                onTap: () async {
                  await context.read<PreferencesState>().clearSearchHistory();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Riwayat pencarian dihapus.'),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: const Text('Firebase Cloud Messaging (FCM)'),
                subtitle: Text(
                  fcm.currentToken ?? 'Token belum tersedia',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      fcm.emitSimulatedNotification(
                        title: 'Pengingat Bacaan',
                        body: 'Jangan lupa lanjutkan buku referensi minggu ini!',
                      );
                    },
                    icon: const Icon(Icons.notifications_outlined),
                    label: const Text('Uji Notifikasi Foreground'),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.tonalIcon(
          key: const Key('logout_button'),
          onPressed: () => context.read<AuthState>().signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar Akun'),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
