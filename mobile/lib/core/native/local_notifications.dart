import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';


abstract final class FinGrowLocalNotifications {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _pendingRouteKey = 'fingrow.pending.notification.route';
  static const String _channelId = 'fingrow_updates';


  static void Function(String route)? onSelectRoute;

  static Future<void>? _initialization;

  static Future<void> initialize() => _initialization ??= _initialize()
      .catchError((Object error, StackTrace stack) {
        _initialization = null;
        Error.throwWithStackTrace(error, stack);
      });

  static Future<void> _initialize() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          unawaited(_dispatch(payload).catchError((_) {}));
        }
      },
    );
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        'FinGrow updates',
        description: 'Document reviews, AI replies and reminders',
        importance: Importance.high,
      ),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final payload = launch?.didNotificationLaunchApp == true
        ? launch?.notificationResponse?.payload
        : null;
    if (payload != null && payload.isNotEmpty) {
      await _dispatch(payload).catchError((_) {});
    }
  }

  static Future<bool> requestPermission() async {
    try {
      await initialize();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> show({
    required String title,
    required String body,
    required String route,
    int id = 0,
  }) async {
    try {
      await initialize();
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            'FinGrow updates',
            channelDescription: 'Document reviews, AI replies and reminders',
            importance: Importance.high,
            priority: Priority.high,
            onlyAlertOnce: true,
            visibility: NotificationVisibility.private,
            icon: 'ic_notification',
          ),
        ),
        payload: route,
      );
    } catch (_) {

    }
  }

  static Future<void> cancel(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  static Future<void> _dispatch(String route) async {
    final handler = onSelectRoute;
    if (handler != null) {
      handler(route);
      return;
    }
    await _storage.write(key: _pendingRouteKey, value: route);
  }


  static Future<String?> takePendingRoute() async {
    await initialize().catchError((_) {});
    try {
      final route = await _storage.read(key: _pendingRouteKey);
      if (route != null) await _storage.delete(key: _pendingRouteKey);
      return route;
    } catch (_) {
      return null;
    }
  }
}
