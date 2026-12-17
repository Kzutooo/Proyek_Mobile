import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'services/fcm_service.dart';
import 'services/firestore_service.dart';
import 'services/library_repository.dart';
import 'services/open_library_service.dart';
import 'state/auth_state.dart';
import 'state/library_state.dart';
import 'state/preferences_storage_state.dart';
import 'storage/local_database.dart';
import 'storage/preferences_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  bool firebaseReady = false;
  if (DefaultFirebaseOptions.isConfigured) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      FirebaseMessaging.onBackgroundMessage(
        firebaseMessagingBackgroundHandler,
      );
      firebaseReady = true;
    } catch (e) {
      debugPrint('Firebase gagal diinisialisasi, beralih ke mode lokal: $e');
    }
  }

  final preferencesStorage = SharedPreferencesStorage();
  final preferencesState = PreferencesState(preferencesStorage);
  await preferencesState.loadPreferences();

  final cloudService = FirestoreLibraryService(enabled: firebaseReady);
  final fcmService = FcmService(
    cloudService: cloudService,
    enabled: firebaseReady,
  );
  final repository = LibraryRepository(
    apiService: OpenLibraryService(),
    localStorage: SqliteLocalDatabase(),
    cloudService: cloudService,
  );

  runApp(
    BukuKampusApp(
      authState: AuthState(firebaseEnabled: firebaseReady),
      preferencesState: preferencesState,
      libraryState: LibraryState(repository),
      fcmService: fcmService,
    ),
  );
}

class BukuKampusApp extends StatelessWidget {
  final AuthState authState;
  final PreferencesState preferencesState;
  final LibraryState libraryState;
  final FcmService fcmService;

  const BukuKampusApp({
    super.key,
    required this.authState,
    required this.preferencesState,
    required this.libraryState,
    required this.fcmService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthState>.value(value: authState),
        ChangeNotifierProvider<PreferencesState>.value(value: preferencesState),
        ChangeNotifierProvider<LibraryState>.value(value: libraryState),
        Provider<FcmService>.value(value: fcmService),
      ],
      child: Selector<PreferencesState, bool>(
        selector: (_, pref) => pref.isDarkMode,
        builder: (context, isDarkMode, _) {
          return MaterialApp(
            title: 'BukuKampus',
            debugShowCheckedModeBanner: false,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF1B4965),
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF5FA8D3),
                brightness: Brightness.dark,
              ),
            ),
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
