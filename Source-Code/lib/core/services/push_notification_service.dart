import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Top-level background message handler required by Firebase Cloud Messaging.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM background message: ${message.messageId}');
}

/// Supported FCM topic names for FodderFinder notifications.
class NotificationTopics {
  NotificationTopics._();

  static const String bookingUpdates = 'booking_updates';
  static const String shortageAlerts = 'shortage_alerts';
  static const String priceAlerts = 'price_alerts';
}

/// Represents a push or in-app notification item.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.topic,
    required this.receivedAt,
  });

  final String id;
  final String title;
  final String body;
  final String topic;
  final DateTime receivedAt;
}

/// Firebase Cloud Messaging service for booking updates, shortage alerts,
/// and price notifications.
class PushNotificationService {
  PushNotificationService({FirebaseMessaging? messaging})
      : _messaging = messaging;

  static final PushNotificationService instance = PushNotificationService();

  final FirebaseMessaging? _messaging;

  final ValueNotifier<Map<String, bool>> topicSubscriptions =
      ValueNotifier<Map<String, bool>>({
    NotificationTopics.bookingUpdates: true,
    NotificationTopics.shortageAlerts: true,
    NotificationTopics.priceAlerts: true,
  });

  final ValueNotifier<List<AppNotification>> notifications =
      ValueNotifier<List<AppNotification>>([]);

  FirebaseMessaging? get _fcm {
    try {
      return _messaging ?? FirebaseMessaging.instance;
    } catch (_) {
      return null;
    }
  }

  Future<void> initialize() async {
    final fcm = _fcm;
    if (fcm == null) return;
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await fcm.requestPermission();
      await fcm.getToken();

      for (final entry in topicSubscriptions.value.entries) {
        if (entry.value) {
          await fcm.subscribeToTopic(entry.key);
        }
      }

      FirebaseMessaging.onMessage.listen(_handleRemoteMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteMessage);
    } catch (e) {
      debugPrint('FCM initialization skipped: $e');
    }
  }

  void _handleRemoteMessage(RemoteMessage message) {
    final title = message.notification?.title ?? 'FodderFinder Update';
    final body = message.notification?.body ?? '';
    final topic = (message.data['topic'] as String?) ??
        NotificationTopics.bookingUpdates;
    notifyLocal(title: title, body: body, topic: topic);
  }

  Future<void> setTopicEnabled(String topic, bool enabled) async {
    final updated = Map<String, bool>.from(topicSubscriptions.value);
    updated[topic] = enabled;
    topicSubscriptions.value = updated;

    final fcm = _fcm;
    if (fcm == null) return;
    try {
      if (enabled) {
        await fcm.subscribeToTopic(topic);
      } else {
        await fcm.unsubscribeFromTopic(topic);
      }
    } catch (e) {
      debugPrint('FCM topic update skipped: $e');
    }
  }

  void notifyLocal({
    required String title,
    required String body,
    required String topic,
  }) {
    if (topicSubscriptions.value[topic] == false) return;
    final item = AppNotification(
      id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      body: body,
      topic: topic,
      receivedAt: DateTime.now(),
    );
    notifications.value = [item, ...notifications.value];
  }
}
