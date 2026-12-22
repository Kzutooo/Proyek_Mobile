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
    apiKey: 'AIzaSyBuSuy2eFbv4r82G1poAilCZT-wIQxDQoQ',
    appId: '1:507267477876:android:0a4c0257bcbaceeec6fc21',
    messagingSenderId: '507267477876',
    projectId: 'mobill-c3804',
    storageBucket: 'mobill-c3804.firebasestorage.app',
  );
}
