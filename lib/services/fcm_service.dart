import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'firestore_service.dart';

/// Top-level background handler untuk FCM (kondisi background & terminated).
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint(
    '[FCM Background] title=${message.notification?.title}, data=${message.data}',
  );
}

class FcmNotificationPayload {
  final String title;
  final String body;
  final String source;
  final DateTime receivedAt;

  const FcmNotificationPayload({
    required this.title,
    required this.body,
    required this.source,
    required this.receivedAt,
  });
}

class FcmService {
  final FirebaseMessaging? _messaging;
  final CloudLibraryService cloudService;

  final StreamController<FcmNotificationPayload> _notificationController =
      StreamController<FcmNotificationPayload>.broadcast();

  String? _currentToken;
  String? get currentToken => _currentToken;
  Stream<FcmNotificationPayload> get onNotification =>
      _notificationController.stream;

  FcmService({
    FirebaseMessaging? messaging,
    required this.cloudService,
    bool enabled = true,
  }) : _messaging = enabled ? (messaging ?? FirebaseMessaging.instance) : null;

  Future<String?> initialize({String? uid}) async {
    if (_messaging == null) {
      _currentToken = 'demo-fcm-token-belum-terhubung-firebase';
      return _currentToken;
    }

    try {
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      debugPrint('[FCM] Permission status: ${settings.authorizationStatus}');

      _messaging.onRegistered.listen((newToken) async {
        _currentToken = newToken;
        if (uid != null) {
          await cloudService.saveFcmToken(uid, newToken);
        }
      });

      await _messaging.register();

      // Foreground
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _emitMessage(message, source: 'foreground');
      });

      // Background -> user taps notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _emitMessage(message, source: 'background');
      });

      // Terminated -> app launched from notification
      final initialMessage = await _messaging.getInitialMessage();
      if (initialMessage != null) {
        _emitMessage(initialMessage, source: 'terminated');
      }

      return _currentToken;
    } catch (e) {
      debugPrint('[FCM] Gagal inisialisasi FCM: $e');
      return null;
    }
  }

  void emitSimulatedNotification({
    required String title,
    required String body,
  }) {
    _notificationController.add(
      FcmNotificationPayload(
        title: title,
        body: body,
        source: 'simulasi',
        receivedAt: DateTime.now(),
      ),
    );
  }

  void _emitMessage(RemoteMessage message, {required String source}) {
    final title =
        message.notification?.title ?? message.data['title']?.toString() ?? 'Pengingat BukuKampus';
    final body =
        message.notification?.body ?? message.data['body']?.toString() ?? 'Waktunya melanjutkan bacaan Anda.';
    _notificationController.add(
      FcmNotificationPayload(
        title: title,
        body: body,
        source: source,
        receivedAt: DateTime.now(),
      ),
    );
  }

  void dispose() {
    _notificationController.close();
  }
}
