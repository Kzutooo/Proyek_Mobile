import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/fcm_service.dart';
import '../state/auth_state.dart';
import '../state/library_state.dart';
import '../state/preferences_storage_state.dart';
import 'catalog_page.dart';
import 'profile_settings_page.dart';
import 'reading_list_page.dart';
import 'recommend_book_page.dart';
import 'reviews_page.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  int _selectedIndex = 0;
  StreamSubscription<FcmNotificationPayload>? _fcmSub;

  static const _titles = [
    'Katalog Buku',
    'Daftar Bacaan',
    'Ulasan Pribadi',
    'Profil & Pengaturan',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final uid = context.read<AuthState>().user?.uid;
      context.read<LibraryState>().initialize(uid: uid);

      final fcm = context.read<FcmService>();
      fcm.initialize(uid: uid);
      _fcmSub = fcm.onNotification.listen((payload) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('[${payload.source}] ${payload.title}: ${payload.body}'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _fcmSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthState, AppUser?>((a) => a.user);
    final unsyncedCount = context.select<LibraryState, int>(
      (lib) => lib.unsyncedCount,
    );
    final isDark = context.select<PreferencesState, bool>(
      (pref) => pref.isDarkMode,
    );

    final pages = const <Widget>[
      CatalogPage(),
      ReadingListPage(),
      ReviewsPage(),
      ProfileSettingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        actions: [
          if (unsyncedCount > 0)
            IconButton(
              tooltip: 'Sinkronkan $unsyncedCount data lokal ke Firestore',
              onPressed: () async {
                final summary = await context.read<LibraryState>().syncNow();
                if (!context.mounted) return;
                final msg = context.read<LibraryState>().lastSyncMessage ??
                    'Sinkronisasi selesai (${summary.totalSynced}).';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg)),
                );
              },
              icon: Badge.count(
                count: unsyncedCount,
                child: const Icon(Icons.cloud_upload_outlined),
              ),
            ),
          IconButton(
            tooltip: 'Usulkan Buku Referensi',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RecommendBookPage(),
                ),
              );
            },
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(user?.displayName ?? 'Mahasiswa'),
              accountEmail: Text(user?.email ?? '-'),
              currentAccountPicture: CircleAvatar(
                child: Text(
                  (user?.displayName.isNotEmpty ?? false)
                      ? user!.displayName[0].toUpperCase()
                      : 'M',
                  style: const TextStyle(fontSize: 22),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Katalog Buku'),
              selected: _selectedIndex == 0,
              onTap: () {
                setState(() => _selectedIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmarks_outlined),
              title: const Text('Daftar Bacaan'),
              selected: _selectedIndex == 1,
              onTap: () {
                setState(() => _selectedIndex = 1);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.rate_review_outlined),
              title: const Text('Ulasan Pribadi'),
              selected: _selectedIndex == 2,
              onTap: () {
                setState(() => _selectedIndex = 2);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.send_outlined),
              title: const Text('Usulkan Buku Referensi'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RecommendBookPage(),
                  ),
                );
              },
            ),
            const Divider(),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode Gelap'),
              value: isDark,
              onChanged: (value) {
                context.read<PreferencesState>().toggleDarkMode(value);
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text('Profil & Pengaturan'),
              selected: _selectedIndex == 3,
              onTap: () {
                setState(() => _selectedIndex = 3);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks),
            label: 'Bacaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.rate_review_outlined),
            selectedIcon: Icon(Icons.rate_review),
            label: 'Ulasan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
