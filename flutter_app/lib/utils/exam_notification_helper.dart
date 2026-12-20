import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Cross-platform local notification helper for live exam & homework alerts
/// (iOS UNUserNotificationCenter + Android NotificationChannel).
abstract final class ExamNotificationHelper {
  static const String channelId = 'anadkat_exam_updates';
  static const String _channelName = 'Exam & Homework Updates';
  static const String _channelDesc =
      'Live alerts for exam schedules, results, and new homework at Anadkat Academy.';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> ensureInitialized() async {
    if (_initialized || kIsWeb) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
    );
    try {
      await _plugin.initialize(settings: settings);
      if (Platform.isAndroid) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidImpl?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            _channelName,
            description: _channelDesc,
            importance: Importance.high,
          ),
        );
      }
      _initialized = true;
    } catch (_) {
      // Non-fatal in headless/test environments.
    }
  }

  static Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    await ensureInitialized();
    try {
      if (Platform.isIOS) {
        final iosImpl = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosImpl?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
      if (Platform.isAndroid) {
        final androidImpl = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidImpl?.requestNotificationsPermission();
        return granted ?? false;
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  static Future<void> showExamUpdateNotification({
    required int notificationId,
    required String title,
    required String message,
  }) async {
    if (kIsWeb) return;
    await ensureInitialized();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(''),
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      ),
    );
    try {
      await _plugin.show(
        id: notificationId & 0x7fffffff,
        title: title,
        body: message,
        notificationDetails: details,
      );
    } catch (_) {
      // Permission revoked or unsupported platform.
    }
  }
}
