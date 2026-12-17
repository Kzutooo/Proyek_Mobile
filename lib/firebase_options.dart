import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Placeholder konfigurasi Firebase untuk BukuKampus.
/// Jalankan `flutterfire configure` untuk menimpa file ini dengan konfigurasi
/// project Firebase asli Anda.
class DefaultFirebaseOptions {
  static bool get isConfigured =>
      !android.apiKey.startsWith('PLACEHOLDER');

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions belum dikonfigurasi untuk Web.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions hanya ditargetkan untuk Android.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'PLACEHOLDER_ANDROID_API_KEY',
    appId: '1:000000000000:android:0000000000000000000000',
    messagingSenderId: '000000000000',
    projectId: 'bukukampus-demo',
    storageBucket: 'bukukampus-demo.firebasestorage.app',
  );
}
