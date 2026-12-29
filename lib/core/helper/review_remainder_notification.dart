import 'dart:convert';
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/notification/rating_review_view.dart';
import 'package:nurse_care/router.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart'
    as tz; // Required to initialize timezones

class ReviewNotificationService {
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Call this in your main() or initState()
  Future<void> init() async {
    tz.initializeTimeZones(); // <--- CRITICAL for scheduling in India (IST)

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        _handleNotificationClick(response.payload);
        //   if (response.payload != null) {
        //     // We use your GoRouter rootNavigatorKey to push the new screen
        //     final context = rootNavigatorKey.currentContext;
        //     if (context != null) {
        //       // You can use context.push or context.go depending on your needs
        //       // I recommend pushing the ReviewScreen so they can go back to Home
        //       context.push(
        //         ReviewScreen.path,
        //         extra: {"nurseId": response.payload},
        //       );
        //     }
        //   }
      },
    );
    final NotificationAppLaunchDetails? details =
        await _notifications.getNotificationAppLaunchDetails();

    if (details != null && details.didNotificationLaunchApp) {
      _handleNotificationClick(details.notificationResponse?.payload);
    }
  }

  void _handleNotificationClick(String? payload) {
    if (payload != null) {
      // If the payload is a JSON (from FCM), parse it.
      // If it's just a String (from local schedule), use it directly.
      String nurseId = "";
      try {
        final data = jsonDecode(payload);
        nurseId = data['nurseId'] ?? payload;
      } catch (e) {
        nurseId = payload; // It was just a plain string nurseId
      }

      final context = rootNavigatorKey.currentContext;
      if (context != null) {
        // Use pushReplacement or push
        // We use a slight delay to ensure the ShellRoute/Home is loaded first
        Future.delayed(const Duration(milliseconds: 500), () {
          router.push(ReviewScreen.path, extra: {"nurseId": nurseId});
        });
      }
    }
  }
  // void _handleNotificationClick(String? payload) {
  //   if (payload != null) {
  //     final context = rootNavigatorKey.currentContext;
  //     if (context != null) {
  //       // You can use context.push or context.go depending on your needs
  //       // I recommend pushing the ReviewScreen so they can go back to Home
  //       Future.delayed(Duration(milliseconds: 1000), () {
  //         router.push(ReviewScreen.path, extra: {"nurseId": payload});
  //       });
  //     }
  //     // Give GoRouter a tiny millisecond to settle if the app just started
  //     // Future.delayed(Duration(milliseconds: 500), () {
  //     //   rootNavigatorKey.currentState?.push(
  //     //     MaterialPageRoute(builder: (context) => ReviewScreen(nurseId: payload)),
  //     //   );
  //     // });
  //   }
  // }

  Future<void> requestPermissions() async {
    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _notifications
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      //bool? isExactAlarmAllowed = await androidPlugin?.canScheduleExactAlarms();
      // This requests the "Exact Alarm" permission specifically for Android 13/14+
      await androidImplementation?.requestExactAlarmsPermission();

      // Also request standard notification permission
      await androidImplementation?.requestNotificationsPermission();
    }
  }

  Future<void> scheduleCompletionNotification(
    DateTime endTime,
    String nurseName,
    String nurseId,
  ) async {
    var scheduledDate = tz.TZDateTime.from(endTime, tz.local);

    // 2. SAFETY CHECK: If the time is in the past, add 1 second to make it "now"
    // or return early so it doesn't crash.
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      // If it's for testing and it's already past,
      // just schedule it for 5 seconds from "right now"
      scheduledDate = tz.TZDateTime.now(
        tz.local,
      ).add(const Duration(seconds: 5));
    }
    await _notifications.zonedSchedule(
      0,
      'Appointment Completed',
      'Your session with $nurseName is finished. Please leave a review!',
      scheduledDate,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'appointment_channel',
          'Appointments',
          channelDescription: 'Notifications for completed nursing sessions',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      // THESE TWO ARE THE REQUIRED PARAMETERS IN RECENT VERSIONS:
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      //  matchDateTimeComponents: ,
      // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: nurseId,
    );
  }
}
